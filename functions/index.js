const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendMessageNotification = functions.firestore
  .document("chats/{chatId}/messages/{messageId}")
  .onCreate(async (snapshot, context) => {
    const message = snapshot.data();
    const chatId = context.params.chatId;

    try {
      const chatDoc = await admin.firestore().collection("chats").doc(chatId).get();
      if (!chatDoc.exists) {
        console.error(`Chat document not found: ${chatId}`);
        return null;
      }

      const chatData = chatDoc.data();
      const recipientId = chatData.participants.find((id) => id !== message.senderId);
      if (!recipientId) {
        console.log(`No recipient found for chat: ${chatId}`);
        return null;
      }

      const recipientDoc = await admin.firestore().collection("users").doc(recipientId).get();
      if (!recipientDoc.exists || !recipientDoc.data().fcmToken) {
        console.log(`No FCM token for recipient: ${recipientId}`);
        return null;
      }
      const fcmToken = recipientDoc.data().fcmToken;

      const senderDoc = await admin.firestore().collection("users").doc(message.senderId).get();
      const senderName = senderDoc.exists ? senderDoc.data().name : "Someone";

      let body = "";
      const type = message.messageType || "text";
      if (type === "text") {
        body = message.text || "You received a message";
      } else if (type === "image") {
        body = "You received an image";
      } else if (type === "video") {
        body = "You received a video";
      } else {
        body = "You received a message";
      }

      const payload = {
        notification: {
          title: `New Message from ${senderName}`,
          body: body,
        },
        data: {
          type: "message",
          messageType: type,
          chatId: chatId,
          mediaUrl: message.mediaUrl || "",
        },
        token: fcmToken,
      };

      await admin.messaging().send(payload);
      console.log(`Notification sent to ${recipientId} for chat ${chatId}`);
      return null;
    } catch (error) {
      console.error(`Error sending notification for chat ${chatId}:`, error);
      return null;
    }
  });
