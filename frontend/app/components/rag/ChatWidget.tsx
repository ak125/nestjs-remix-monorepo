/**
 * ChatWidget Component
 *
 * Widget de chat flottant pour le RAG AutoMecanik
 * - Bouton flottant en bas à droite
 * - Panel de chat extensible
 * - Gestion de session persistante
 * - Intégration avec l'API RAG
 */

import { MessageCircle, X, Minimize2 } from "lucide-react";
import { useState, useRef, useEffect, useCallback, memo } from "react";

import { createPortal } from "react-dom";
import { useMatches } from "react-router";

import { useVehiclePersistence } from "~/hooks/useVehiclePersistence";
import { classifyChatIntent } from "~/utils/chat-intent.utils";
import ChatInput from "./ChatInput";
import ChatMessage, { type ChatMessageData } from "./ChatMessage";

interface ChatWidgetProps {
  streamUrl?: string;
}

const ChatWidget = memo(function ChatWidget({
  streamUrl = "/api/rag/chat/stream",
}: ChatWidgetProps) {
  const [vehicle] = useVehiclePersistence();
  const [isOpen, setIsOpen] = useState(false);
  const [isMinimized, setIsMinimized] = useState(false);
  const [messages, setMessages] = useState<ChatMessageData[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [sessionId, setSessionId] = useState<string | null>(null);
  const messagesEndRef = useRef<HTMLDivElement>(null);

  // Scroll to bottom on new message
  useEffect(() => {
    if (messagesEndRef.current) {
      messagesEndRef.current.scrollIntoView({ behavior: "smooth" });
    }
  }, [messages]);

  // Generate session ID on first open
  useEffect(() => {
    if (isOpen && !sessionId) {
      setSessionId(
        `session-${Date.now()}-${Math.random().toString(36).substring(7)}`,
      );
    }
  }, [isOpen, sessionId]);

  const handleSend = useCallback(
    async (content: string) => {
      // Add user message
      const userMessage: ChatMessageData = {
        id: `msg-${Date.now()}`,
        role: "user",
        content,
        timestamp: new Date(),
      };
      setMessages((prev) => [...prev, userMessage]);
      setIsLoading(true);

      // Create placeholder assistant message for progressive fill
      const assistantId = `msg-${Date.now() + 1}`;
      setMessages((prev) => [
        ...prev,
        {
          id: assistantId,
          role: "assistant",
          content: "",
          timestamp: new Date(),
        },
      ]);

      try {
        const intentRouting = classifyChatIntent(content);

        const response = await fetch(streamUrl, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            message: content,
            sessionId,
            context: {
              ...(vehicle
                ? {
                    brand: vehicle.brand,
                    model: vehicle.model,
                    engine: vehicle.engine,
                    year: vehicle.year,
                  }
                : {}),
              intent_routing: intentRouting,
            },
          }),
        });

        if (!response.ok || !response.body) {
          throw new Error(`HTTP ${response.status}`);
        }

        const reader = response.body.getReader();
        const decoder = new TextDecoder();
        let buffer = "";
        let currentEvent = "";

        for (;;) {
          const { done, value } = await reader.read();
          if (done) break;

          buffer += decoder.decode(value, { stream: true });
          const lines = buffer.split("\n");
          buffer = lines.pop() || "";

          for (const line of lines) {
            if (line.startsWith("event: ")) {
              currentEvent = line.slice(7).trim();
            } else if (line.startsWith("data: ")) {
              const data = JSON.parse(line.slice(6));
              switch (currentEvent) {
                case "chunk":
                  setMessages((prev) =>
                    prev.map((m) =>
                      m.id === assistantId
                        ? { ...m, content: m.content + data.text }
                        : m,
                    ),
                  );
                  break;
                case "sources":
                  setMessages((prev) =>
                    prev.map((m) =>
                      m.id === assistantId
                        ? { ...m, sources: data.sources }
                        : m,
                    ),
                  );
                  break;
                case "metadata":
                  if (data.sessionId) setSessionId(data.sessionId);
                  setMessages((prev) =>
                    prev.map((m) =>
                      m.id === assistantId
                        ? {
                            ...m,
                            responseMode: data.responseMode || "answer",
                            needsClarification: Boolean(
                              data.needsClarification,
                            ),
                            clarifyQuestions: Array.isArray(
                              data.clarifyQuestions,
                            )
                              ? data.clarifyQuestions.slice(0, 2)
                              : [],
                            sourcesCitation:
                              typeof data.sourcesCitation === "string"
                                ? data.sourcesCitation
                                : "",
                          }
                        : m,
                    ),
                  );
                  break;
                case "done":
                  setMessages((prev) =>
                    prev.map((m) =>
                      m.id === assistantId
                        ? { ...m, confidence: data.confidence }
                        : m,
                    ),
                  );
                  break;
              }
            }
          }
        }
      } catch (error) {
        console.error("[ChatWidget] Erreur appel RAG:", error);
        setMessages((prev) =>
          prev.map((m) =>
            m.id === assistantId
              ? {
                  ...m,
                  content:
                    "Désolé, je ne suis pas disponible pour le moment. Veuillez réessayer plus tard ou contacter notre support.",
                }
              : m,
          ),
        );
      } finally {
        setIsLoading(false);
      }
    },
    [streamUrl, sessionId, vehicle],
  );

  const compact = useMatches().some(
    (m) =>
      (m.handle as { compactVehicleHeader?: boolean } | undefined)
        ?.compactVehicleHeader === true,
  );
  const [entry, setEntry] = useState<HTMLElement | null>(null);
  const opener = useRef<HTMLButtonElement>(null);
  const closer = useRef<HTMLButtonElement>(null);
  const returnFocus = useRef(false);
  useEffect(() => {
    if (!compact) {
      setEntry(null);
      return;
    }
    const small = window.matchMedia("(max-width: 767.98px)");
    const update = () =>
      setEntry(
        small.matches ? document.getElementById("vehicle-chat-entry") : null,
      );
    update();
    small.addEventListener("change", update);
    return () => small.removeEventListener("change", update);
  }, [compact]);
  const docked = compact && entry;
  useEffect(() => {
    if (!docked) return;
    if (isOpen) closer.current?.focus({ preventScroll: true });
    else if (returnFocus.current) {
      opener.current?.focus({ preventScroll: true });
      returnFocus.current = false;
    }
  }, [docked, isOpen]);

  const handleClose = () => {
    returnFocus.current = Boolean(docked);
    setIsOpen(false);
    setIsMinimized(false);
  };

  const handleToggleMinimize = () => {
    setIsMinimized(!isMinimized);
  };

  // Floating button when closed
  if (!isOpen && docked) {
    return createPortal(
      <button
        type="button"
        ref={opener}
        aria-label="Ouvrir le chat"
        className="flex h-11 w-11 items-center justify-center text-white focus-visible:outline focus-visible:outline-orange-400"
        onClick={() => setIsOpen(true)}
      >
        <MessageCircle className="h-5 w-5" />
      </button>,
      docked,
    );
  }
  if (!isOpen) {
    return (
      <button
        onClick={() => setIsOpen(true)}
        className={`fixed bottom-24 md:bottom-6 right-4 md:right-6 w-14 h-14 bg-gradient-to-r from-orange-500 to-amber-500 text-white rounded-full shadow-lg hover:shadow-xl transition-all duration-300 ${compact ? "hidden md:flex" : "flex"} items-center justify-center z-50 group`}
        aria-label="Ouvrir le chat"
      >
        <MessageCircle className="w-6 h-6 group-hover:scale-110 transition-transform" />
        {/* Notification dot */}
        <span className="absolute top-0 right-0 w-3 h-3 bg-green-500 rounded-full border-2 border-white" />
      </button>
    );
  }

  return (
    <div
      onKeyDown={
        docked
          ? (e) => {
              if (e.key === "Escape") handleClose();
            }
          : undefined
      }
      style={docked ? { maxHeight: "calc(100dvh - 13.5rem)" } : undefined}
      className={`fixed bottom-24 md:bottom-6 right-4 md:right-6 bg-white rounded-2xl shadow-2xl z-50 flex flex-col transition-all duration-300 ${
        isMinimized
          ? "w-[calc(100vw-2rem)] sm:w-80 h-14"
          : "w-[calc(100vw-2rem)] sm:w-96 h-[32rem]"
      }`}
    >
      {/* Header */}
      <div className="flex items-center justify-between px-4 py-3 bg-gradient-to-r from-orange-500 to-amber-500 rounded-t-2xl">
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 bg-white/20 rounded-full flex items-center justify-center">
            <MessageCircle className="w-4 h-4 text-white" />
          </div>
          <div>
            <h3 className="text-white font-semibold text-sm">
              Assistant AutoMecanik
            </h3>
            <p className="text-white/80 text-xs">
              {isLoading ? "En train de répondre..." : "En ligne"}
            </p>
          </div>
        </div>
        <div className="flex items-center gap-1">
          <button
            onClick={docked ? handleClose : handleToggleMinimize}
            className="p-1.5 hover:bg-white/20 rounded-full transition-colors"
            aria-label={
              docked ? "Replier le chat" : isMinimized ? "Agrandir" : "Réduire"
            }
          >
            <Minimize2 className="w-4 h-4 text-white" />
          </button>
          <button
            ref={closer}
            onClick={handleClose}
            className="p-1.5 hover:bg-white/20 rounded-full transition-colors"
            aria-label="Fermer"
          >
            <X className="w-4 h-4 text-white" />
          </button>
        </div>
      </div>

      {/* Chat content (hidden when minimized) */}
      {!isMinimized && (
        <>
          {/* Messages */}
          <div className="flex-1 overflow-y-auto p-4 space-y-4">
            {messages.length === 0 ? (
              <div className="text-center text-gray-500 mt-8">
                <MessageCircle className="w-12 h-12 mx-auto mb-3 text-gray-300" />
                <p className="text-sm font-medium">Bienvenue !</p>
                <p className="text-xs mt-1">
                  Posez-moi une question sur les livraisons, retours, ou
                  garanties.
                </p>
              </div>
            ) : (
              messages.map((msg) => <ChatMessage key={msg.id} message={msg} />)
            )}
            <div ref={messagesEndRef} />
          </div>

          {/* Input */}
          <ChatInput onSend={handleSend} isLoading={isLoading} />
        </>
      )}
    </div>
  );
});

export default ChatWidget;
