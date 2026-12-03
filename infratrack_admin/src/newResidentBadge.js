const parseResidentId = (value) => {
  if (value === null || value === undefined || value === "") return null;
  const id = Number(value);
  return Number.isSafeInteger(id) && id >= 0 ? id : null;
};

const storageKey = (userId) => `infratrack.newResidentBadge.${userId}`;

export function getNewestResidentId(residents) {
  return residents.reduce(
    (newestId, resident) =>
      Math.max(newestId, parseResidentId(resident?.id) ?? 0),
    0,
  );
}

export function countNewResidentAccounts(residents, lastSeenId) {
  const cursor = parseResidentId(lastSeenId);
  if (cursor === null) return 0;

  return residents.filter((resident) => {
    const id = parseResidentId(resident?.id);
    return id !== null && id > cursor;
  }).length;
}

export function getVisibleNewResidentCount(
  residents,
  lastSeenId,
  isUsersPageOpen,
) {
  return isUsersPageOpen ? 0 : countNewResidentAccounts(residents, lastSeenId);
}

export function getResidentBadgeCursor(storage, userId) {
  if (!storage || userId === null || userId === undefined) return null;
  const value = storage.getItem(storageKey(userId));
  return value === null ? null : parseResidentId(value);
}

export function saveResidentBadgeCursor(storage, userId, newestId) {
  const candidate = parseResidentId(newestId);
  if (
    !storage ||
    userId === null ||
    userId === undefined ||
    candidate === null
  ) {
    return null;
  }

  const cursor = Math.max(
    getResidentBadgeCursor(storage, userId) ?? 0,
    candidate,
  );
  storage.setItem(storageKey(userId), String(cursor));
  return cursor;
}
