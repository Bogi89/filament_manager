
"use strict";

/** FilaLog Monitoring 2.0 – isolated Firestore overview tests. */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const crypto = require("node:crypto");
const {createOverviewHandler} = require("./overview");

const NOW = new Date("2026-11-05T12:00:00.000Z");
const ADMIN_UID = "test-monitoring-admin";

/**
 * @param {boolean} enabled Test input.
 * @return {Object} Test configuration.
 */
function createTestConfig(enabled = true) {
  return {
    isMonitoringEnabled: () => enabled,
    isAdmin: (uid) => uid === ADMIN_UID,
    ADMIN_UIDS: [ADMIN_UID],
    MONITORING_GENERATION: "test-generation",
    COLLECTIONS: {generations: "monitoringV2Test"},
  };
}

/**
 * @param {string} uid Registered user ID.
 * @return {string} Hashed monitoring identifier.
 */
function registeredHash(uid) {
  return crypto.createHash("sha256")
      .update(`registered:${uid}`, "utf8")
      .digest("hex");
}

/**
 * @param {Array} users User fixtures.
 * @param {Array} events Event fixtures.
 * @param {Array} conversions Conversion fixtures.
 * @return {Object} Firestore test double.
 */
function createFakeFirestore(users = [], events = [], conversions = []) {
  const collections = new Map();
  const root = "monitoringV2Test/test-generation";

  for (const user of users) {
    collections.set(`${root}/users/${user.id}/days`, user.days.map((day) => ({
      id: day,
      data: {},
    })));
  }

  collections.set(`${root}/users`, users.map((user) => ({
    id: user.id,
    data: {
      firstActiveDay: user.firstDay,
      userType: user.userType || "registered",
    },
  })));

  collections.set(`${root}/events`, events.map((event, index) => ({
    id: `event-${index}`,
    data: event,
  })));

  collections.set(`${root}/conversions`, conversions.map(
      (conversion, index) => ({
        id: `conversion-${index}`,
        data: conversion,
      }),
  ));

  /**
   * @param {string} path Document path.
   * @return {Object} Document reference.
   */
  function documentReference(path) {
    return {
      path,
      collection: (name) => collectionReference(`${path}/${name}`),
    };
  }

  /**
   * @param {string} path Collection path.
   * @return {Object} Collection reference.
   */
  function collectionReference(path) {
    return {
      limit: (maximum) => ({
        get: async () => {
          const docs = (collections.get(path) || [])
              .slice(0, maximum)
              .map((document) => ({
                id: document.id,
                ref: documentReference(`${path}/${document.id}`),
                data: () => document.data,
              }));

          return {
            size: docs.length,
            docs,
          };
        },
      }),
      doc: (id) => documentReference(`${path}/${id}`),
    };
  }

  return {
    collection: (name) => collectionReference(name),
  };
}

/**
 * @return {Object} Authenticated administrator request.
 */
function adminRequest() {
  return {
    auth: {uid: ADMIN_UID},
    data: {},
  };
}

/**
 * @param {Object} db Firestore test double.
 * @param {boolean} enabled Monitoring status.
 * @return {Function} Overview handler.
 */
function createHandler(db, enabled = true) {
  return createOverviewHandler(db, {
    config: createTestConfig(enabled),
    nowProvider: () => NOW,
  });
}

/**
 * @return {Array} Registered user fixtures.
 */
function sampleUsers() {
  return [
    {
      id: "user-a",
      firstDay: "2026-11-01",
      days: ["2026-11-01", "2026-11-02", "2026-11-05"],
    },
    {
      id: "user-b",
      firstDay: "2026-11-03",
      days: ["2026-11-03", "2026-11-05"],
    },
    {
      id: "user-c",
      firstDay: "2026-10-01",
      days: ["2026-10-01"],
    },
    {
      id: "user-d",
      firstDay: "2026-11-05",
      days: ["2026-11-05"],
    },
  ];
}

/**
 * @return {Array} Cross-platform event fixtures.
 */
function samplePlatformEvents() {
  return [
    {
      eventName: "app_started",
      platform: "android",
      userId: "user-a",
      day: "2026-11-01",
    },
    {
      eventName: "app_resumed",
      platform: "android",
      userId: "user-a",
      day: "2026-11-02",
    },
    {
      eventName: "screen_viewed",
      screenName: "dashboard",
      platform: "android",
      userId: "user-a",
      day: "2026-11-05",
    },
    {
      eventName: "filament_added",
      platform: "android",
      userId: "user-b",
      day: "2026-11-05",
    },
    {
      eventName: "app_started",
      platform: "web",
      userId: "user-a",
      day: "2026-11-03",
    },
    {
      eventName: "screen_viewed",
      screenName: "calculator",
      platform: "web",
      userId: "user-a",
      day: "2026-11-05",
    },
    {
      eventName: "screen_viewed",
      screenName: "calculator",
      platform: "web",
      userId: "user-d",
      day: "2026-11-05",
    },
    {
      eventName: "calculation_completed",
      platform: "web",
      userId: "user-d",
      day: "2026-11-05",
    },
    {
      eventName: "app_started",
      platform: "web",
      userId: "user-c",
      day: "2026-10-01",
    },
  ];
}

test("Disabled monitoring returns no statistics", async () => {
  const result = await createHandler(
      createFakeFirestore(),
      false,
  )(adminRequest());

  assert.equal(result.enabled, false);
  assert.equal(result.reason, "monitoring_disabled");
});

test("Administrator can access monitoring", async () => {
  const result = await createHandler(
      createFakeFirestore(),
  )(adminRequest());

  assert.equal(result.enabled, true);
  assert.equal(result.version, 2);
  assert.equal(result.users.totalTracked, 0);
});

test("Unauthenticated requests are rejected", async () => {
  await assert.rejects(
      createHandler(createFakeFirestore())({data: {}}),
      (error) => error.code === "unauthenticated",
  );
});

test("Non-admin users are rejected", async () => {
  await assert.rejects(
      createHandler(createFakeFirestore())({
        auth: {uid: "unauthorized-user"},
        data: {},
      }),
      (error) => error.code === "permission-denied",
  );
});

test("DAU WAU and MAU count unique users", async () => {
  const result = await createHandler(
      createFakeFirestore(sampleUsers()),
  )(adminRequest());

  assert.deepEqual(result.users, {
    totalTracked: 4,
    newToday: 1,
    activeToday: 3,
    active7Days: 3,
    active30Days: 3,
    returning: 2,
  });
});

test("Retention uses eligible cohorts only", async () => {
  const result = await createHandler(
      createFakeFirestore(sampleUsers()),
  )(adminRequest());

  assert.deepEqual(result.retention.day1, {
    day: 1,
    eligibleUsers: 3,
    returnedUsers: 1,
    ratePercent: 33.33,
  });

  assert.deepEqual(result.retention.day7, {
    day: 7,
    eligibleUsers: 1,
    returnedUsers: 0,
    ratePercent: 0,
  });

  assert.deepEqual(result.retention.day30, {
    day: 30,
    eligibleUsers: 1,
    returnedUsers: 0,
    ratePercent: 0,
  });
});

test("Events and screen views are counted", async () => {
  const events = [
    {eventName: "app_started"},
    {eventName: "screen_viewed", screenName: "dashboard"},
    {eventName: "screen_viewed", screenName: "calculator"},
    {eventName: "screen_viewed", screenName: "calculator"},
    {eventName: "calculation_completed"},
    {eventName: "filament_added"},
  ];

  const result = await createHandler(
      createFakeFirestore([], events),
  )(adminRequest());

  assert.equal(result.usage.totalEvents, 6);
  assert.equal(result.usage.events.app_started, 1);
  assert.equal(result.usage.events.screen_viewed, 3);
  assert.equal(result.usage.events.calculation_completed, 1);
  assert.equal(result.usage.events.filament_added, 1);
  assert.equal(result.usage.screenViews.dashboard, 1);
  assert.equal(result.usage.screenViews.calculator, 2);
});

test("Exceeding user limit is rejected", async () => {
  const users = [];

  for (let index = 0; index < 5001; index++) {
    users.push({
      id: `user-${index}`,
      firstDay: "2026-11-05",
      days: ["2026-11-05"],
    });
  }

  await assert.rejects(
      createHandler(createFakeFirestore(users))(adminRequest()),
      (error) => error.code === "resource-exhausted",
  );
});

test("Android and web event counters are independent", async () => {
  const result = await createHandler(
      createFakeFirestore(sampleUsers(), samplePlatformEvents()),
  )(adminRequest());

  assert.equal(result.usage.totalEvents, 9);
  assert.equal(result.platforms.android.usage.totalEvents, 4);
  assert.equal(result.platforms.web.usage.totalEvents, 5);
  assert.equal(result.platforms.android.usage.events.app_started, 1);
  assert.equal(result.platforms.web.usage.events.app_started, 2);
  assert.equal(result.platforms.android.usage.events.filament_added, 1);
  assert.equal(result.platforms.web.usage.events.filament_added, 0);
});

test("A user active on Android and web is unique overall", async () => {
  const result = await createHandler(
      createFakeFirestore(sampleUsers(), samplePlatformEvents()),
  )(adminRequest());

  assert.equal(result.users.totalTracked, 4);
  assert.equal(result.platforms.android.users.totalTracked, 2);
  assert.equal(result.platforms.web.users.totalTracked, 3);
  assert.equal(result.platforms.android.users.activeToday, 2);
  assert.equal(result.platforms.web.users.activeToday, 2);
});

test("DAU WAU and MAU are calculated separately for each platform",
    async () => {
      const result = await createHandler(
          createFakeFirestore(sampleUsers(), samplePlatformEvents()),
      )(adminRequest());

      assert.deepEqual({
        dau: result.platforms.android.users.activeToday,
        wau: result.platforms.android.users.active7Days,
        mau: result.platforms.android.users.active30Days,
      }, {
        dau: 2,
        wau: 2,
        mau: 2,
      });

      assert.deepEqual({
        dau: result.platforms.web.users.activeToday,
        wau: result.platforms.web.users.active7Days,
        mau: result.platforms.web.users.active30Days,
      }, {
        dau: 2,
        wau: 2,
        mau: 2,
      });
    });

test("Platform retention uses platform-specific first active day",
    async () => {
      const result = await createHandler(
          createFakeFirestore(sampleUsers(), samplePlatformEvents()),
      )(adminRequest());

      assert.deepEqual(result.platforms.android.retention.day1, {
        day: 1,
        eligibleUsers: 1,
        returnedUsers: 1,
        ratePercent: 100,
      });

      assert.deepEqual(result.platforms.web.retention.day1, {
        day: 1,
        eligibleUsers: 2,
        returnedUsers: 0,
        ratePercent: 0,
      });

      assert.equal(
          result.platforms.android.retention.day7.eligibleUsers,
          0,
      );

      assert.equal(
          result.platforms.android.retention.day7.ratePercent,
          null,
      );
    });

test("Screen views are grouped by platform", async () => {
  const result = await createHandler(
      createFakeFirestore(sampleUsers(), samplePlatformEvents()),
  )(adminRequest());

  assert.equal(result.usage.screenViews.dashboard, 1);
  assert.equal(result.usage.screenViews.calculator, 2);
  assert.equal(result.platforms.android.usage.screenViews.dashboard, 1);

  assert.equal(
      result.platforms.android.usage.screenViews.calculator,
      undefined,
  );

  assert.equal(result.platforms.web.usage.screenViews.calculator, 2);
});

test("Unclassified platform events do not affect platform metrics",
    async () => {
      const events = [
        ...samplePlatformEvents(),
        {
          eventName: "app_started",
          platform: "unknown",
          userId: "user-x",
          day: "2026-11-05",
        },
        {
          eventName: "app_started",
          userId: "user-y",
          day: "2026-11-05",
        },
      ];

      const result = await createHandler(
          createFakeFirestore(sampleUsers(), events),
      )(adminRequest());

      assert.equal(result.usage.totalEvents, 11);
      assert.equal(result.usage.events.app_started, 5);
      assert.equal(result.unclassifiedEvents, 2);
      assert.equal(result.platforms.android.usage.totalEvents, 4);
      assert.equal(result.platforms.web.usage.totalEvents, 5);
    });

test("Guest counts are separate from registered users", async () => {
  const users = [
    {
      id: "guest-1",
      userType: "guest",
      firstDay: "2026-11-01",
      days: ["2026-11-01", "2026-11-05"],
    },
    {
      id: "guest-2",
      userType: "guest",
      firstDay: "2026-11-05",
      days: ["2026-11-05"],
    },
    {
      id: "registered-1",
      userType: "registered",
      firstDay: "2026-11-05",
      days: ["2026-11-05"],
    },
  ];

  const result = await createHandler(
      createFakeFirestore(users),
  )(adminRequest());

  assert.equal(result.guests.totalTracked, 2);
  assert.equal(result.guests.newToday, 1);
  assert.equal(result.guests.returning, 1);
  assert.equal(result.users.totalTracked, 1);
  assert.equal(result.users.activeToday, 1);
});

test("Operational metrics use trusted payment and inventory data",
    async () => {
      const db = createFakeFirestore();
      const originalCollection = db.collection;

      const fixture = {
        guestAnalytics: [
          {id: "g1", data: {hasFilaments: true}},
          {id: "g2", data: {hasFilaments: false}},
          {
            id: "g3",
            data: {
              hasFilaments: true,
              accountTransferCompleted: true,
            },
          },
          {id: "g4", data: {}},
        ],
        purchaseAnalytics: [
          {
            id: "p1",
            data: {
              provider: "paddle",
              environment: "live",
              currency: "EUR",
              amount: 1999,
            },
          },
          {
            id: "p2",
            data: {
              provider: "paddle",
              environment: "sandbox",
              currency: "EUR",
              amount: 1999,
            },
          },
          {
            id: "p3",
            data: {
              provider: "google_play",
              plan: "monthly",
              currency: "EUR",
              amount: 249,
            },
          },
        ],
        appData: [
          {
            id: "main",
            uid: "a",
            data: {
              filaments: [{}],
              premiumActive: true,
              premiumProvider: "paddle",
              paddleEnvironment: "live",
              paddleSubscriptionStatus: "active",
            },
          },
          {
            id: "main",
            uid: "b",
            data: {
              filaments: [],
              premiumActive: true,
              premiumProvider: "google_play",
              premiumPlan: "monthly",
              googlePlaySubscriptionState:
                  "SUBSCRIPTION_STATE_ACTIVE",
            },
          },
          {
            id: "main",
            uid: "c",
            data: {
              filaments: [],
              premiumActive: true,
              premiumProvider: "paddle",
              paddleEnvironment: "sandbox",
              paddleSubscriptionStatus: "active",
            },
          },
        ],
      };

      const reference = (docs) => ({
        limit: (maximum) => ({
          get: async () => {
            const selected = docs.slice(0, maximum);

            return {
              size: selected.length,
              docs: selected.map((entry) => ({
                id: entry.id,
                data: () => entry.data,
                ref: {
                  parent: {
                    parent: {id: entry.uid},
                  },
                },
              })),
            };
          },
        }),
      });

      db.collection = (name) => fixture[name] ?
        reference(fixture[name]) : originalCollection(name);

      db.collectionGroup = (name) =>
        reference(fixture[name] || []);

      const result = await createHandler(db)(adminRequest());

      assert.deepEqual(result.operational.guests, {
        total: 4,
        withFilaments: 1,
        withoutFilaments: 1,
        transferred: 1,
        unknownFilamentStatus: 1,
      });

      assert.equal(result.operational.registered.withFilaments, 1);
      assert.equal(result.operational.premium.activePaid, 2);

      assert.equal(
          result.operational.premium.activeManualOrUnverified,
          1,
      );

      assert.equal(result.operational.purchases.paddleLive.count, 1);
      assert.equal(result.operational.purchases.googlePlay.monthly, 1);
    });

test("Administrator history is excluded from users and events",
    async () => {
      const adminHash = registeredHash(ADMIN_UID);

      const users = [
        {
          id: adminHash,
          firstDay: "2026-11-05",
          days: ["2026-11-05"],
        },
        {
          id: "real-user",
          firstDay: "2026-11-05",
          days: ["2026-11-05"],
        },
      ];

      const events = [
        {
          eventName: "app_started",
          platform: "web",
          userId: adminHash,
          day: "2026-11-05",
        },
        {
          eventName: "app_started",
          platform: "web",
          userId: "real-user",
          day: "2026-11-05",
        },
      ];

      const result = await createHandler(
          createFakeFirestore(users, events),
      )(adminRequest());

      assert.equal(result.users.totalTracked, 1);
      assert.equal(result.users.activeToday, 1);
      assert.equal(result.usage.totalEvents, 1);
      assert.equal(result.usage.events.app_started, 1);
      assert.equal(result.platforms.web.users.totalTracked, 1);
      assert.equal(result.platforms.web.usage.totalEvents, 1);
    });

test("Administrator screen views are excluded historically",
    async () => {
      const adminHash = registeredHash(ADMIN_UID);

      const events = [
        {
          eventName: "screen_viewed",
          screenName: "dashboard",
          platform: "web",
          userId: adminHash,
          day: "2026-11-05",
        },
        {
          eventName: "screen_viewed",
          screenName: "calculator",
          platform: "web",
          userId: "real-user",
          day: "2026-11-05",
        },
      ];

      const result = await createHandler(
          createFakeFirestore([], events),
      )(adminRequest());

      assert.equal(result.usage.totalEvents, 1);
      assert.equal(result.usage.events.screen_viewed, 1);
      assert.equal(result.usage.screenViews.dashboard, undefined);
      assert.equal(result.usage.screenViews.calculator, 1);
      assert.equal(result.platforms.web.usage.totalEvents, 1);
    });

test("Administrator conversions are excluded historically",
    async () => {
      const adminHash = registeredHash(ADMIN_UID);

      const conversions = [
        {registeredUserId: adminHash},
        {registeredUserId: "real-user"},
      ];

      const result = await createHandler(
          createFakeFirestore([], [], conversions),
      )(adminRequest());

      assert.equal(result.guests.convertedToRegistered, 1);
    });

test("Administrator app inventory is excluded from operational data",
    async () => {
      const db = createFakeFirestore();
      const originalCollection = db.collection;

      const reference = (entries) => ({
        limit: (maximum) => ({
          get: async () => {
            const docs = entries.slice(0, maximum).map((entry) => ({
              id: entry.id,
              data: () => entry.data,
              ref: {
                parent: {
                  parent: {id: entry.uid},
                },
              },
            }));

            return {
              size: docs.length,
              docs,
            };
          },
        }),
      });

      db.collection = (name) => {
        if (name === "guestAnalytics" ||
            name === "purchaseAnalytics") {
          return reference([]);
        }

        return originalCollection(name);
      };

      db.collectionGroup = (name) => {
        if (name !== "appData") return reference([]);

        return reference([
          {
            id: "main",
            uid: ADMIN_UID,
            data: {
              filaments: [{id: "admin-filament"}],
              premiumActive: true,
              premiumProvider: "paddle",
              paddleEnvironment: "live",
              paddleSubscriptionStatus: "active",
            },
          },
          {
            id: "main",
            uid: "real-user",
            data: {
              filaments: [{id: "real-filament"}],
              premiumActive: false,
            },
          },
        ]);
      };

      const result = await createHandler(db)(adminRequest());

      assert.equal(result.operational.registered.totalWithAppData, 1);
      assert.equal(result.operational.registered.withFilaments, 1);
      assert.equal(result.operational.premium.activeTotal, 0);
      assert.equal(result.operational.premium.activePaid, 0);
    });

/** Firebase Auth totals are separate from tracked activity. */
test("Firebase Auth totals include every page and exclude accounts",
    async () => {
      const calls = [];
      const auth = {
        listUsers: async (limit, token) => {
          calls.push({limit, token});
          if (!token) {
            return {
              users: [
                {
                  uid: ADMIN_UID,
                  email: "admin@example.test",
                  metadata: {creationTime: "2026-11-05T01:00:00Z"},
                },
                {
                  uid: "a",
                  email: "a@example.test",
                  metadata: {creationTime: "2026-11-05T08:00:00Z"},
                },
                {
                  uid: "guest",
                  providerData: [],
                  metadata: {creationTime: "2026-11-05T08:00:00Z"},
                },
              ],
              pageToken: "next",
            };
          }
          return {
            users: [
              {
                uid: "b",
                providerData: [{providerId: "google.com"}],
                metadata: {creationTime: "2026-10-01T08:00:00Z"},
              },
              {
                uid: "c",
                phoneNumber: "+49123456789",
                metadata: {creationTime: "2026-11-03T08:00:00Z"},
              },
            ],
          };
        },
      };
      const result = await createOverviewHandler(createFakeFirestore(), {
        config: createTestConfig(),
        nowProvider: () => NOW,
        auth,
      })(adminRequest());
      assert.deepEqual(result.accounts, {
        source: "firebase_auth",
        timezone: "UTC",
        total: 3,
        newToday: 1,
        newLast7Days: 2,
        newLast30Days: 2,
        anonymousAuthAccounts: 1,
      });
      assert.equal(result.users.totalTracked, 0);
      assert.deepEqual(calls, [
        {limit: 1000, token: undefined},
        {limit: 1000, token: "next"},
      ]);
    });

test("Firebase Auth failure rejects overview instead of zero accounts",
    async () => {
      const handler = createOverviewHandler(createFakeFirestore(), {
        config: createTestConfig(),
        nowProvider: () => NOW,
        auth: {
          listUsers: async () => {
            throw new Error("Auth unavailable");
          },
        },
      });
      await assert.rejects(handler(adminRequest()), /Auth unavailable/);
    });

test("Unauthorized requests never call Firebase Auth", async () => {
  let calls = 0;
  const handler = createOverviewHandler(createFakeFirestore(), {
    config: createTestConfig(),
    nowProvider: () => NOW,
    auth: {
      listUsers: async () => {
        calls++;
        return {users: []};
      },
    },
  });
  await assert.rejects(
      handler({auth: {uid: "not-admin"}}),
      (error) => error.code === "permission-denied",
  );
  assert.equal(calls, 0);
});
