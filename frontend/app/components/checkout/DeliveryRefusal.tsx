import { Link } from "react-router";

/** Adresse non servie : le texte vient du serveur, il n'est pas reformulé ici. */
export function DeliveryRefusal({
  message,
  children,
}: {
  message: string;
  children?: React.ReactNode;
}) {
  return (
    <div
      role="alert"
      className="rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700"
    >
      <p>{message}</p>
      <div className="flex flex-wrap gap-x-4">
        <Link
          to="/contact"
          className="flex min-h-11 items-center font-medium underline underline-offset-2"
        >
          Formulaire de contact
        </Link>
        {children}
      </div>
    </div>
  );
}
