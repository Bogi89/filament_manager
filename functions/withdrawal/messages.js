"use strict";

const SUPPORT_EMAIL = "support@filalog.de";

const copy = {
  de: {
    subject: "FilaLog – Eingangsbestätigung zum Widerruf",
    introduction: "Deine Widerrufserklärung zu einem unmittelbar mit FilaLog geschlossenen Vertrag ist eingegangen.",
    declaration: "Erklärung: Hiermit widerrufe ich den angegebenen Vertrag bzw. Vertragsteil.",
    reference: "Vorgangsnummer",
    time: "Eingang (UTC)",
    name: "Name",
    email: "E-Mail für die Eingangsbestätigung",
    contract: "Vertrag bzw. Vertragsteil",
    caveat: "Dies bestätigt den Eingang deiner Erklärung, nicht die abschließende rechtliche Prüfung oder eine Rückerstattung. Bei Fragen:",
  },
  en: {
    subject: "FilaLog – Confirmation of receipt of withdrawal",
    introduction: "Your withdrawal declaration for a contract concluded directly with FilaLog has been received.",
    declaration: "Declaration: I hereby withdraw from the specified contract or part of the contract.",
    reference: "Reference",
    time: "Received (UTC)",
    name: "Name",
    email: "Email for confirmation of receipt",
    contract: "Contract or part of contract",
    caveat: "This confirms receipt of your declaration, not a final legal assessment or a refund. For questions:",
  },
};

function declarationDetails(record, language) {
  return [
    `${language.reference}: ${record.id}`,
    `${language.time}: ${record.receivedAt}`,
    language.declaration,
    `${language.name}: ${record.name}`,
    `${language.email}: ${record.email}`,
    `${language.contract}:`,
    ...record.contract.split("\n").map((line) => `  ${line}`),
  ].join("\n");
}

/**
 * Construct plain-text messages from the committed server record.
 * Only the fixed support mailbox is the sender/reply-to address.
 * The future dispatcher must load the accepted record from its repository,
 * not provide client-supplied record data directly.
 */
function buildWithdrawalMessages(record) {
  if (!record || record.declaration !== "withdraw-direct-filalog-contract" ||
      !Object.hasOwn(copy, record.locale)) {
    throw new Error("invalid-accepted-record");
  }
  const language = copy[record.locale];
  const details = declarationDetails(record, language);
  return {
    customer: {
      from: SUPPORT_EMAIL,
      replyTo: SUPPORT_EMAIL,
      to: record.email,
      subject: `${language.subject} – ${record.id}`,
      text: [
        language.introduction, "", details, "",
        `${language.caveat} ${SUPPORT_EMAIL}`,
      ].join("\n"),
    },
    support: {
      from: SUPPORT_EMAIL,
      replyTo: SUPPORT_EMAIL,
      to: SUPPORT_EMAIL,
      subject: `FilaLog – Neuer direkter Widerruf – ${record.id}`,
      text: [
        "Eine Widerrufserklärung für einen direkten FilaLog-Vertrag wurde erfasst.",
        "", details, "",
        "Bitte prüfe den Vorgang. Es wurde keine automatische Kündigung,",
        "Kontolöschung oder Rückerstattung ausgelöst.",
      ].join("\n"),
    },
  };
}

module.exports = {buildWithdrawalMessages};
