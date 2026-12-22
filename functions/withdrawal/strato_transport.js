"use strict";

const {buildWithdrawalMessages} = require("./messages");
const {
  STATUS, assertAcceptedRecord, fieldFor, messageIdFor,
} = require("./delivery_state");

const EMAIL = "support@filalog.de";

function smtpFailure(error) {
  // A positive SMTP acceptance cannot be inferred from a connection error.
  // Only definite negative replies at known message stages or definite
  // pre-connection errors permit automated retries.
  const command = typeof error?.command === "string" ? error.command.toUpperCase() : "";
  const replyCode = error?.responseCode;
  const knownStage = /^(CONN|EHLO|HELO|AUTH(?: [A-Z0-9_-]+)?|MAIL FROM|RCPT TO|DATA)$/.test(command);
  if (knownStage && Number.isInteger(replyCode) && replyCode >= 400 && replyCode <= 499) {
    return {status: STATUS.retryable, code: "smtp-temporary-rejection"};
  }
  if (knownStage && Number.isInteger(replyCode) && replyCode >= 500 && replyCode <= 599) {
    return {status: STATUS.failed, code: "smtp-permanent-rejection"};
  }
  if (error?.code === "EDNS" ||
      (error?.code === "ETIMEDOUT" &&
       ["CONNECT_TIMEOUT", "GREETING_TIMEOUT"].includes(error.timeoutType))) {
    return {status: STATUS.retryable, code: "smtp-before-connection"};
  }
  return {status: STATUS.uncertain, code: "smtp-ambiguous"};
}

/**
 * SMTP adapter with injected Nodemailer-compatible createTransport.
 *
 * No package import, credential lookup, connection or send happens at module
 * load time. The future server integration injects the approved library and
 * secret at runtime. Unit tests exclusively inject a fake transport.
 */
function createStratoWithdrawalTransport({createTransport, password}) {
  if (typeof createTransport !== "function" ||
      typeof password !== "string" || password.length === 0) {
    throw new Error("invalid-strato-configuration");
  }
  let transporter;
  try {
    transporter = createTransport({
      host: "smtp.strato.de",
      port: 465,
      secure: true,
      auth: {user: EMAIL, pass: password},
      tls: {minVersion: "TLSv1.2", rejectUnauthorized: true},
      pool: false,
      connectionTimeout: 10000,
      greetingTimeout: 10000,
      socketTimeout: 15000,
      socketCloseTimeout: 2000,
      dnsTimeout: 10000,
      logger: false,
      debug: false,
      disableFileAccess: true,
      disableUrlAccess: true,
      maxRecipients: 1,
    });
  } catch {
    throw new Error("invalid-strato-configuration");
  }
  if (!transporter || typeof transporter.sendMail !== "function") {
    throw new Error("invalid-strato-transport");
  }
  return {
    async send(record, kind) {
      // Only a committed, validated withdrawal record and known message kind
      // can reach the fixed sender and one permitted recipient.
      assertAcceptedRecord(record);
      fieldFor(kind);
      const message = buildWithdrawalMessages(record)[kind];
      const messageId = messageIdFor(record.id, kind);
      try {
        const result = await transporter.sendMail({
          from: EMAIL,
          replyTo: EMAIL,
          to: {address: message.to, name: ""},
          envelope: {from: EMAIL, to: [message.to]},
          subject: message.subject,
          text: message.text,
          messageId,
          signal: AbortSignal.timeout(30000),
          disableFileAccess: true,
          disableUrlAccess: true,
        });
        if (Array.isArray(result?.accepted) && result.accepted.length === 1 &&
            result.accepted[0] === message.to &&
            Array.isArray(result.rejected) && result.rejected.length === 0) {
          // SMTP acceptance is not evidence of delivery into an inbox.
          return {status: STATUS.accepted, code: "smtp-accepted"};
        }
        return {status: STATUS.uncertain, code: "smtp-ambiguous"};
      } catch (error) {
        // Never return or store error.message, SMTP response, password or PII.
        return smtpFailure(error);
      }
    },
  };
}

module.exports = {createStratoWithdrawalTransport, smtpFailure};
