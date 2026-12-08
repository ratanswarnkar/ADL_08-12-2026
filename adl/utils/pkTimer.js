export function startPKTimer(pk_uid, endTime, onEnd) {
  const delay = endTime.getTime() - Date.now();
  setTimeout(() => onEnd(pk_uid), delay);
}