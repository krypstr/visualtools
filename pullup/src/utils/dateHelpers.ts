import { formatDistanceToNow, differenceInMinutes, differenceInHours, format } from 'date-fns';

export function timeUntil(isoDate: string): string {
  const target = new Date(isoDate);
  const now = new Date();
  const minutesDiff = differenceInMinutes(target, now);

  if (minutesDiff < 0) return 'Happening now';
  if (minutesDiff < 60) return `in ${minutesDiff}m`;

  const hoursDiff = differenceInHours(target, now);
  if (hoursDiff < 24) return `in ${hoursDiff}h`;

  return format(target, 'EEE, h:mmaaa');
}

export function timeAgo(isoDate: string): string {
  return formatDistanceToNow(new Date(isoDate), { addSuffix: true });
}

export function formatHangoutTime(isoDate: string): string {
  const date = new Date(isoDate);
  const now = new Date();
  const minutesDiff = differenceInMinutes(date, now);

  if (minutesDiff < 0 && Math.abs(minutesDiff) < 60) return 'Happening now';
  if (minutesDiff >= 0 && minutesDiff < 60) return `in ${minutesDiff} min`;

  const hoursDiff = differenceInHours(date, now);
  if (hoursDiff >= 0 && hoursDiff < 24) return `Today at ${format(date, 'h:mmaaa')}`;

  return format(date, 'EEE, MMM d • h:mmaaa');
}

export function isExpired(expiresAt: string): boolean {
  return new Date(expiresAt) < new Date();
}
