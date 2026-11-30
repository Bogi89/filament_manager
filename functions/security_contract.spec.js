"use strict";
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {validateEvent} = require("./monitoring_v2/events");

test("event payload rejects extra fields including personal data", () => {
  const base = {
    eventId: "valid_event_id_123456",
    eventName: "guest_started",
    platform: "web",
  };
  for (const extra of [
    {guestId: "private-id"}, {email: "person@example.org"},
    {uid: "private-id"}, {details: {filament: "secret"}},
  ]) {
    assert.throws(() => validateEvent({...base, ...extra}), TypeError);
  }
});
test("screen name only permitted on screen_viewed", () => {
  const base = {eventId: "valid_event_id_123456", platform: "web"};
  assert.throws(() => validateEvent({
    ...base, eventName: "app_started", screenName: "dashboard",
  }), TypeError);
  assert.equal(validateEvent({
    ...base, eventName: "screen_viewed", screenName: "dashboard",
  }).screenName, "dashboard");
});
