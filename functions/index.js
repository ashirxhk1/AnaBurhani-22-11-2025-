const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

// Utility: send notification to a user by uid
async function sendNotificationToUser(uid, title, body) {
  const userDoc = await db.collection("users").doc(uid).get();
  if (!userDoc.exists) return;
  const token = userDoc.get("fcmToken");
  if (!token) return;

  await admin.messaging().send({
    token,
    notification: { title, body },
  });
}

// Ensure static super admin "I Am New"
exports.ensureSuperAdmin = functions.https.onCall(async (data, context) => {
  const email = "iamnew@superadmin.com";
  const displayName = "I Am New";

  // Check if exists in Firestore
  const query = await db
    .collection("users")
    .where("role", "==", "super_admin")
    .where("displayName", "==", displayName)
    .limit(1)
    .get();

  if (!query.empty) {
    return { status: "exists" };
  }

  // Create user in Auth
  let userRecord;
  try {
    userRecord = await admin.auth().getUserByEmail(email);
  } catch (e) {
    userRecord = await admin.auth().createUser({
      email,
      password: "SuperAdmin123!",
      displayName,
    });
  }

  const now = admin.firestore.Timestamp.now();
  await db.collection("users").doc(userRecord.uid).set({
    displayName,
    email,
    mobileNumber: "",
    role: "super_admin",
    status: "approved",
    assignedMurshidId: null,
    createdAt: now,
    updatedAt: now,
    fcmToken: null,
  });

  return { status: "created", uid: userRecord.uid };
});

// On new Murshid signup: notify super admin(s)
exports.onMurshidSignup = functions.firestore
  .document("users/{userId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (data.role !== "murshid") return;

    const superAdmins = await db
      .collection("users")
      .where("role", "==", "super_admin")
      .get();

    await Promise.all(
      superAdmins.docs.map((sa) =>
        sendNotificationToUser(
          sa.id,
          "New Murshid Signup",
          `${data.displayName} has requested Murshid approval.`,
        ),
      ),
    );
  });

// On new Mureed signup: notify Murshid or Super Admin
exports.onMureedSignup = functions.firestore
  .document("users/{userId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (data.role !== "mureed") return;

    const assignedMurshidId = data.assignedMurshidId;
    if (!assignedMurshidId || assignedMurshidId === "super_admin_iamnew") {
      // Notify super admin
      const superAdmins = await db
        .collection("users")
        .where("role", "==", "super_admin")
        .get();
      await Promise.all(
        superAdmins.docs.map((sa) =>
          sendNotificationToUser(
            sa.id,
            "New Mureed Signup",
            `${data.displayName} has requested to join.`,
          ),
        ),
      );
    } else {
      await sendNotificationToUser(
        assignedMurshidId,
        "New Mureed Assigned",
        `${data.displayName} has requested you as Murshid.`,
      );
    }
  });

// On approval/rejection: notify Mureed
exports.onUserStatusChange = functions.firestore
  .document("users/{userId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status === after.status) return;
    if (after.role !== "mureed") return;

    const status = after.status;
    let msg = "";
    if (status === "approved") {
      msg = "Your account has been approved.";
    } else if (status === "rejected") {
      msg = "Your account has been rejected.";
    } else {
      return;
    }

    await sendNotificationToUser(
      context.params.userId,
      "Account Status Updated",
      msg,
    );
  });

// On task assignment: notify assigned Mureeds
exports.onTaskCreate = functions.firestore
  .document("tasks/{taskId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const mureedIds = data.assignedToMureedIds || [];
    const title = data.title || "New Task Assigned";

    await Promise.all(
      mureedIds.map((uid) =>
        sendNotificationToUser(
          uid,
          "New Task Assigned",
          `You have a new task: ${title}`,
        ),
      ),
    );
  });
