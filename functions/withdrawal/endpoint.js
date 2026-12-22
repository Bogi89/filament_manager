"use strict";

const {isIP} = require("node:net");
const {acceptWithdrawal} = require("./intake");
const {createFirestoreWithdrawalRepository} = require("./firestore_repository");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalDispatcher} = require("./dispatcher");
const {createWithdrawalHttpHandler} = require("./http_handler");

/**
 * Assemble the existing server-only withdrawal modules into one HTTP handler.
 *
 * The deployment wrapper must explicitly inject the verified transport
 * source address. Never read arbitrary X-Forwarded-For, req.body.ip, etc. in
 * this module. The production proxy chain is not verified by local tests.
 *
 * No Firebase export, Hosting rewrite, scheduling or credential access is
 * installed by importing or testing this file.
 */
function createDirectWithdrawalEndpoint({
  firestore, rateKey, transport, getTrustedSource,
  clock = Date.now, origins, admission,
}) {
  if (!Buffer.isBuffer(rateKey) || rateKey.length !== 32 ||
      typeof getTrustedSource !== "function" || typeof clock !== "function") {
    throw new Error("invalid-withdrawal-endpoint-configuration");
  }
  // Separate copy of the secret; no user-controlled input can replace it.
  const key = Buffer.from(rateKey);
  const deliveryRepository = createWithdrawalDeliveryRepository({firestore, clock});
  const dispatch = createWithdrawalDispatcher({repository: deliveryRepository, transport});

  return createWithdrawalHttpHandler({
    origins, admission, dispatch,
    async accept(input, req) {
      const sourceAddress = await getTrustedSource(req);
      if (typeof sourceAddress !== "string" || sourceAddress.includes("%") ||
          sourceAddress.length > 64 || !isIP(sourceAddress)) {
        // Failure to obtain a trusted address is a server availability
        // problem; it is not a consumer validation failure.
        throw new Error("unverified-source-address");
      }
      const repository = createFirestoreWithdrawalRepository({
        firestore, rateKey: key, sourceAddress,
      });
      return acceptWithdrawal(input, {
        repository, clock: () => new Date(clock()),
      });
    },
  });
}

module.exports = {createDirectWithdrawalEndpoint};
