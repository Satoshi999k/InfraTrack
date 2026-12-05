export const FCM_MULTICAST_BATCH_SIZE = 500;
export function splitFcmTokens(tokens) {
  const batches = [];
  for (let offset = 0; offset < tokens.length; offset += FCM_MULTICAST_BATCH_SIZE) {
    batches.push(tokens.slice(offset, offset + FCM_MULTICAST_BATCH_SIZE));
  }
  return batches;
}

export function createAndroidPushMessage(tokens, data) {
  return {
    tokens,
    notification: {
      title: data.title,
      body: data.message,
    },
    data,
    android: { priority: "high" },
  };
}
