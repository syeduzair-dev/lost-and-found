import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

// ── Helper: send FCM to a user ─────────────────────────────
async function sendToUser(
  userId: string,
  title: string,
  body: string,
  data: Record<string, string> = {},
): Promise<void> {
  const userSnap = await db.collection('users').doc(userId).get();
  const fcmToken = userSnap.data()?.fcmToken as string | undefined;
  if (!fcmToken) return;

  try {
    await messaging.send({
      token: fcmToken,
      notification: { title, body },
      data,
      android: {
        notification: {
          channelId: 'lost_found_channel',
          priority: 'high',
          sound: 'default',
        },
      },
      apns: {
        payload: {
          aps: { sound: 'default', badge: 1 },
        },
      },
    });
  } catch (err: any) {
    // Token stale – remove it
    if (err.code === 'messaging/registration-token-not-registered') {
      await db.collection('users').doc(userId).update({ fcmToken: admin.firestore.FieldValue.delete() });
    }
  }
}

// ── Helper: write a Firestore notification doc ─────────────
async function writeNotification(
  userId: string,
  title: string,
  body: string,
  type: string,
  relatedId?: string,
): Promise<void> {
  await db.collection('notifications').add({
    userId,
    title,
    body,
    type,
    relatedId: relatedId ?? null,
    isRead: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

// ══════════════════════════════════════════════════════════════
// TRIGGER 1: New item posted → notify all users (optional)
// ══════════════════════════════════════════════════════════════
export const onNewItem = functions.firestore
  .document('items/{itemId}')
  .onCreate(async (snap, context) => {
    const item = snap.data();
    if (!item || !item.isApproved) return;

    const { itemId } = context.params;
    const poster = item.postedByName as string;
    const title = item.title as string;
    const status = item.status as string; // 'lost' | 'found'

    // Notify the poster as confirmation
    await writeNotification(
      item.postedById as string,
      '✅ Post Published',
      `Your "${title}" post is now live.`,
      'newItem',
      itemId,
    );

    // Optionally: notify all users who have recently posted similar items
    // (keyword matching – kept lightweight to avoid quota issues)
    const keywords = title.toLowerCase().split(' ').filter((w: string) => w.length > 3);
    if (keywords.length === 0) return;

    const oppositeStatus = status === 'lost' ? 'found' : 'lost';
    const similarSnap = await db
      .collection('items')
      .where('status', '==', oppositeStatus)
      .where('isApproved', '==', true)
      .limit(20)
      .get();

    const notified = new Set<string>();
    for (const doc of similarSnap.docs) {
      const other = doc.data();
      if (other.postedById === item.postedById) continue;
      if (notified.has(other.postedById as string)) continue;

      const otherTitle = (other.title as string).toLowerCase();
      const hasMatch = keywords.some((kw: string) => otherTitle.includes(kw));
      if (!hasMatch) continue;

      notified.add(other.postedById as string);
      await writeNotification(
        other.postedById as string,
        '🔔 Possible Match Found',
        `A "${status}" post for "${title}" was just posted. Check if it matches your item.`,
        'itemMatch',
        itemId,
      );
      await sendToUser(
        other.postedById as string,
        '🔔 Possible Match Found',
        `A "${status}" post for "${title}" was just posted.`,
        { type: 'itemMatch', itemId },
      );
    }
  });

// ══════════════════════════════════════════════════════════════
// TRIGGER 2: New claim submitted → notify item owner
// ══════════════════════════════════════════════════════════════
export const onNewClaim = functions.firestore
  .document('claims/{claimId}')
  .onCreate(async (snap, context) => {
    const claim = snap.data();
    if (!claim) return;

    const itemSnap = await db.collection('items').doc(claim.itemId as string).get();
    if (!itemSnap.exists) return;
    const item = itemSnap.data()!;
    const ownerId = item.postedById as string;

    const msg = `${claim.claimedByName} submitted a claim for your "${claim.itemTitle}" post.`;

    await writeNotification(ownerId, '✋ New Claim Request', msg, 'claimRequest', claim.itemId as string);
    await sendToUser(ownerId, '✋ New Claim Request', msg, {
      type: 'claimRequest',
      itemId: claim.itemId as string,
      claimId: context.params.claimId,
    });
  });

// ══════════════════════════════════════════════════════════════
// TRIGGER 3: Claim status updated → notify claimant
// ══════════════════════════════════════════════════════════════
export const onClaimStatusChange = functions.firestore
  .document('claims/{claimId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after  = change.after.data();
    if (!before || !after) return;
    if (before.status === after.status) return; // no status change

    const claimantId = after.claimedById as string;
    const itemTitle  = after.itemTitle as string;
    const newStatus  = after.status as string;

    let title = '';
    let body  = '';
    let type  = '';

    if (newStatus === 'approved') {
      title = '🎉 Claim Approved!';
      body  = `Your claim for "${itemTitle}" has been approved. Contact the owner to arrange pickup.`;
      type  = 'claimApproved';
    } else if (newStatus === 'rejected') {
      title = '❌ Claim Rejected';
      body  = `Your claim for "${itemTitle}" was not approved. You can submit a new claim with more details.`;
      type  = 'claimRejected';
    } else {
      return;
    }

    await writeNotification(claimantId, title, body, type, after.itemId as string);
    await sendToUser(claimantId, title, body, {
      type,
      itemId: after.itemId as string,
      claimId: context.params.claimId,
    });

    // If approved → mark item as 'claimed'
    if (newStatus === 'approved') {
      await db.collection('items').doc(after.itemId as string).update({ status: 'claimed' });
    }
  });

// ══════════════════════════════════════════════════════════════
// TRIGGER 4: New chat message → notify recipient
// ══════════════════════════════════════════════════════════════
export const onNewMessage = functions.firestore
  .document('chats/{chatId}/messages/{msgId}')
  .onCreate(async (snap, context) => {
    const msg = snap.data();
    if (!msg) return;

    const chatSnap = await db.collection('chats').doc(context.params.chatId).get();
    if (!chatSnap.exists) return;
    const chat = chatSnap.data()!;

    // Notify everyone in the chat except the sender
    const recipients = (chat.participantIds as string[]).filter(
      (id) => id !== msg.senderId,
    );

    for (const recipientId of recipients) {
      const preview = (msg.content as string).length > 60
        ? (msg.content as string).slice(0, 60) + '…'
        : msg.content as string;

      await sendToUser(
        recipientId,
        `💬 ${msg.senderName}`,
        preview,
        { type: 'message', chatId: context.params.chatId },
      );
    }
  });

// ══════════════════════════════════════════════════════════════
// SCHEDULED: daily cleanup of 30-day-old read notifications
// ══════════════════════════════════════════════════════════════
export const cleanOldNotifications = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async () => {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - 30);
    const cutoffTs = admin.firestore.Timestamp.fromDate(cutoff);

    const old = await db
      .collection('notifications')
      .where('isRead', '==', true)
      .where('createdAt', '<', cutoffTs)
      .limit(500)
      .get();

    const batch = db.batch();
    old.docs.forEach((d) => batch.delete(d.ref));
    await batch.commit();

    console.log(`Deleted ${old.size} old notifications.`);
  });
