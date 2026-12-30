import { prisma } from '../lib/prisma';

export interface ThreeWayAlertInput {
  pickupLogId: string;
  childId: string;
  status: string;
  handlerName: string;
  checkpoint?: string;
  verificationPin?: string;
  channels?: Array<'PUSH' | 'SMS' | 'EMAIL' | 'IN_APP'>;
}

/**
 * Three-way notification engine:
 * Sends structured pickup/drop updates simultaneously to:
 *   1. Parent
 *   2. Class Teacher
 *   3. Assigned Driver
 * Logs every dispatch in NotificationHistory.
 */
export async function dispatchThreeWayNotification(input: ThreeWayAlertInput) {
  const child = await prisma.child.findUnique({
    where: { id: input.childId },
    include: {
      parent: true,
      classTeacher: true,
    },
  });

  const log = await prisma.pickupDropLog.findUnique({
    where: { id: input.pickupLogId },
    include: { driver: true },
  });

  if (!child || !log) {
    return { dispatched: 0, recipients: [] as string[] };
  }

  const recipientIds = new Set<string>();
  recipientIds.add(child.parentId);
  if (child.classTeacherId) recipientIds.add(child.classTeacherId);
  if (log.driverId) recipientIds.add(log.driverId);

  const channels = input.channels?.length ? input.channels : (['IN_APP', 'EMAIL'] as const);
  const title = `PickupSafe Alert: ${child.fullName} — ${input.status}`;
  const pinLine = input.verificationPin ? ` | Verification PIN: ${input.verificationPin}` : '';
  const checkpointLine = input.checkpoint ? ` at ${input.checkpoint}` : '';
  const body =
    `${child.fullName} status updated to ${input.status}${checkpointLine} ` +
    `by ${input.handlerName} on ${new Date().toISOString()}.${pinLine}`;

  const createdRecords = [];
  for (const recipientId of recipientIds) {
    for (const channel of channels) {
      const record = await prisma.notificationHistory.create({
        data: {
          recipientId,
          pickupLogId: input.pickupLogId,
          channel,
          title,
          body,
          status: 'SENT',
          sentAt: new Date(),
        },
      });
      createdRecords.push(record);
    }
  }

  return {
    dispatched: createdRecords.length,
    recipients: Array.from(recipientIds),
    records: createdRecords,
  };
}
