"use strict";

const {acceptWithdrawal} = require("./intake");
const {createPublicWithdrawalRepository} = require("./public_repository");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalDispatcher} = require("./dispatcher");
const {createWithdrawalHttpHandler} = require("./http_handler");

/**
 * Explicit IP-independent HTTP assembly; no Firebase export or rewrite.
 * Choose one ingress before deployment. This factory intentionally never
 * interprets req.ip, socket addresses or forwarded headers as client identity.
 * A malicious caller may still exhaust the shared budget; availability,
 * alternate withdrawal channels, monitoring and platform costs must be
 * reviewed separately before enabling the endpoint.
 */
function createPublicWithdrawalEndpoint({firestore, rateKey, transport,
  clock = Date.now, origins, admission}) {
  if (typeof clock !== "function") throw new Error("invalid-withdrawal-endpoint-configuration");
  const repository = createPublicWithdrawalRepository({firestore, rateKey});
  const dispatch = createWithdrawalDispatcher({
    repository: createWithdrawalDeliveryRepository({firestore, clock}), transport,
  });
  return createWithdrawalHttpHandler({
    origins, admission, dispatch,
    accept: (input) => acceptWithdrawal(input, {repository, clock: () => new Date(clock())}),
  });
}

module.exports = {createPublicWithdrawalEndpoint};
