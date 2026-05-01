const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.createEmployee = functions.https.onCall(async (data, context) => {
  try {
    const user = await admin.auth().createUser({
      email: data.email,
      password: data.password,
      displayName: data.name,
    });

    await admin.firestore().collection("users").doc(user.uid).set({
      name: data.name,
      email: data.email,
      role: "employee",
    });

    return { success: true };
  } catch (e) {
    throw new functions.https.HttpsError("unknown", e.message);
  }
});