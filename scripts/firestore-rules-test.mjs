/**
 * Firestore rules checks against the local emulator only.
 * `demo-seasons` is the local emulator project id, not a cloud project. Refuses to run unless
 * FIRESTORE_EMULATOR_HOST is set (firebase emulators:exec sets it).
 */
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
} from "firebase/firestore";

const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST;
if (!emulatorHost) {
  console.error(
    "FIRESTORE_EMULATOR_HOST is not set. Run npm run test:rules so this hits the local emulator only.",
  );
  process.exit(1);
}

const [host, portText] = emulatorHost.split(":");
const port = Number(portText);
const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const rules = readFileSync(resolve(root, "firestore.rules"), "utf8");

function hkToday(now = new Date()) {
  const hk = new Date(now.getTime() + 8 * 60 * 60 * 1000);
  const month = String(hk.getUTCMonth() + 1).padStart(2, "0");
  const day = String(hk.getUTCDate()).padStart(2, "0");
  return `${hk.getUTCFullYear()}-${month}-${day}`;
}

function shiftDate(iso, days) {
  const [year, month, day] = iso.split("-").map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  date.setUTCDate(date.getUTCDate() + days);
  const nextMonth = String(date.getUTCMonth() + 1).padStart(2, "0");
  const nextDay = String(date.getUTCDate()).padStart(2, "0");
  return `${date.getUTCFullYear()}-${nextMonth}-${nextDay}`;
}

function checkIn(day, { mood = "mild", note = null } = {}) {
  const stamp = new Date("2026-01-01T00:00:00.000Z");
  return {
    log_date: day,
    hot_flashes: "none",
    night_sweats: "mild",
    sleep: "moderate",
    mood,
    brain_fog: "none",
    joint_pain: "severe",
    period: "skip",
    note,
    created_at: stamp,
    updated_at: stamp,
  };
}

const today = hkToday();
const yesterday = shiftDate(today, -1);
const projectId = process.env.GCLOUD_PROJECT || "demo-seasons";

const testEnv = await initializeTestEnvironment({
  projectId,
  firestore: { rules, host, port },
});

try {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), "clinics/AMBER"), {
      code: "AMBER",
      name: "Amber Health",
      region: "Hong Kong",
      created_at: new Date(),
    });
  });

  const anon = testEnv.unauthenticatedContext();
  const aliceDb = testEnv.authenticatedContext("alice").firestore();
  const bobDb = testEnv.authenticatedContext("bob").firestore();

  await assertFails(getDoc(doc(anon.firestore(), "clinics/AMBER")));
  await assertFails(getDoc(doc(anon.firestore(), "profiles/alice")));
  await assertFails(
    setDoc(doc(anon.firestore(), `check_ins/alice/days/${today}`), checkIn(today)),
  );

  await assertFails(getDocs(collection(aliceDb, "clinics")));
  const amber = await assertSucceeds(getDoc(doc(aliceDb, "clinics/AMBER")));
  assert.equal(amber.data().name, "Amber Health");
  await assertFails(
    setDoc(doc(aliceDb, "clinics/OTHER"), {
      code: "OTHER",
      name: "Other",
      region: "Hong Kong",
      created_at: new Date(),
    }),
  );
  await assertFails(deleteDoc(doc(aliceDb, "clinics/AMBER")));

  const created = new Date("2026-01-01T00:00:00.000Z");
  await assertSucceeds(
    setDoc(doc(aliceDb, "profiles/alice"), {
      email: "alice@example.com",
      display_name: "Alice",
      created_at: created,
      updated_at: created,
    }),
  );
  await assertFails(getDoc(doc(bobDb, "profiles/alice")));
  await assertFails(
    setDoc(doc(aliceDb, "profiles/bob"), {
      email: null,
      display_name: null,
      created_at: created,
      updated_at: created,
    }),
  );

  const enrollment = {
    clinic_id: "AMBER",
    status: "active",
    created_at: created,
    ended_at: null,
  };
  await assertFails(setDoc(doc(aliceDb, "enrollments/bob"), enrollment));
  await assertFails(
    setDoc(doc(aliceDb, "enrollments/alice"), { ...enrollment, status: "ended" }),
  );
  await assertSucceeds(setDoc(doc(aliceDb, "enrollments/alice"), enrollment));
  await assertFails(getDoc(doc(bobDb, "enrollments/alice")));
  await assertFails(
    updateDoc(doc(aliceDb, "enrollments/alice"), { status: "ended" }),
  );

  const missingMood = checkIn(today);
  delete missingMood.mood;
  await assertFails(
    setDoc(doc(aliceDb, `check_ins/alice/days/${today}`), missingMood),
  );
  await assertFails(
    setDoc(
      doc(aliceDb, `check_ins/alice/days/${yesterday}`),
      checkIn(yesterday),
    ),
  );
  await assertSucceeds(
    setDoc(doc(aliceDb, `check_ins/alice/days/${today}`), checkIn(today)),
  );
  await assertSucceeds(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${today}`), {
      note: "Woke warm around 2.",
      updated_at: new Date(),
    }),
  );
  await assertSucceeds(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${today}`), {
      overall_feeling: "okay",
      updated_at: new Date(),
    }),
  );
  await assertSucceeds(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${today}`), {
      overall_feeling: null,
      updated_at: new Date(),
    }),
  );
  await assertFails(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${today}`), {
      overall_feeling: "awful",
      updated_at: new Date(),
    }),
  );
  await assertFails(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${today}`), {
      created_at: new Date(),
    }),
  );

  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(
      doc(context.firestore(), `check_ins/alice/days/${yesterday}`),
      checkIn(yesterday),
    );
  });
  await assertFails(
    updateDoc(doc(aliceDb, `check_ins/alice/days/${yesterday}`), {
      note: "too late",
      updated_at: new Date(),
    }),
  );
  await assertFails(
    getDoc(doc(bobDb, `check_ins/alice/days/${today}`)),
  );

  console.log(
    `firestore rules ok (Hong Kong today ${today}, emulator ${emulatorHost})`,
  );
} finally {
  await testEnv.cleanup();
}
