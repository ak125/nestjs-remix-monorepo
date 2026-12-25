import { SITE_CONFIG } from "~/config/site";
import { useReturnPolicy, useShippingPolicy } from "~/hooks/useRootData";
import { buildFaqFallback } from "./constants";

interface HomepageJsonLdProps {
  faqs?: Array<{ question: string; answer: string }>;
}

export default function HomepageJsonLd({ faqs }: HomepageJsonLdProps) {
  const shippingPolicy = useShippingPolicy();
  const returnPolicy = useReturnPolicy();
  const faqItems =
    faqs && faqs.length > 0
      ? faqs.map((f) => ({ q: f.question, a: f.answer }))
      : buildFaqFallback(shippingPolicy, returnPolicy);
  return (
    <script
      type="application/ld+json"
      dangerouslySetInnerHTML={{
        __html: JSON.stringify({
          "@context": "https://schema.org",
          "@graph": [
            {
              "@type": "WebSite",
              "@id": "https://www.automecanik.com/#website",
              url: "https://www.automecanik.com",
              name: "Automecanik",
              description:
                "Pièces détachées auto pour toutes marques et modèles",
              potentialAction: {
                "@type": "SearchAction",
                target: {
                  "@type": "EntryPoint",
                  urlTemplate:
                    "https://www.automecanik.com/recherche?q={search_term_string}",
                },
                "query-input": "required name=search_term_string",
              },
            },
            {
              "@type": "AutoPartsStore",
              "@id": "https://www.automecanik.com/#store",
              name: "Automecanik",
              description:
                "Catalogue de pièces détachées auto pour toutes marques et modèles",
              url: "https://www.automecanik.com",
              logo: SITE_CONFIG.logo.url,
              image: "https://www.automecanik.com/logo-og-v2.webp",
              priceRange: "€€",
              address: {
                "@type": "PostalAddress",
                addressCountry: "FR",
              },
            },
            {
              "@type": "FAQPage",
              "@id": "https://www.automecanik.com/#faq",
              mainEntity: faqItems.map((faq) => ({
                "@type": "Question",
                name: faq.q,
                acceptedAnswer: {
                  "@type": "Answer",
                  text: faq.a,
                },
              })),
            },
          ],
        }),
      }}
    />
  );
}
