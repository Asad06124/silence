const functions = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendMessageNotification = functions.firestore.onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    const message = event.data.data();
    const chatId = event.params.chatId;

    try {
      // Get chat document
      const chatDoc = await admin.firestore()
        .collection("chats")
        .doc(chatId)
        .get();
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

      // Get recipient's FCM token
      const recipientDoc = await admin.firestore()
        .collection("users")
        .doc(recipientId)
        .get();
      if (!recipientDoc.exists || !recipientDoc.data().fcmToken) {
        console.log(`No FCM token for recipient: ${recipientId}`);
        return null;
      }
      const fcmToken = recipientDoc.data().fcmToken;

      // Get sender's name
      const senderDoc = await admin.firestore()
        .collection("users")
        .doc(message.senderId)
        .get();
      const senderName = senderDoc.exists ? senderDoc.data().name : "Someone";

      // Determine notification body
      let body = "";
      if (message.messageType === "text") {
        body = message.text || "You received a message";
      } else if (message.messageType === "image") {
        body = "You received an image";
      } else if (message.messageType === "video") {
        body = "You received a video";
      } else {
        body = "You received a message";
      }

      // Notification payload
      const payload = {
        "notification": {
          "title": `New Message from ${senderName}`,
          "body": body,
        },
        "data": {
          "type": "message",
          "messageType": message.messageType || "text",
          "chatId": chatId,
          "mediaUrl": message.mediaUrl || "",
        },
        "token": fcmToken,
        "android": {
          "priority": "high",
        },
        "apns": {
          "payload": {
            "aps": {
              "contentAvailable": true,
            },
          },
        },
      };

      // Send notification
      await admin.messaging().send(payload);
      console.log(`Notification sent to recipient: ${recipientId} for chat: ${chatId}`);

      return null;
    } catch (error) {
      console.error(`Error in sendMessageNotification for chat ${chatId}:`, error);
      return null;
    }
  });
