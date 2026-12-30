import { PrismaClient } from '@prisma/client';
import { hashPassword } from '../src/services/authService';

const prisma = new PrismaClient();

async function main() {
  const passwordHash = hashPassword('PickupSafe123!');

  const parent = await prisma.user.upsert({
    where: { email: 'parent.demo@pickupsafe.app' },
    update: {},
    create: {
      role: 'PARENT',
      fullName: 'Priya Nair',
      email: 'parent.demo@pickupsafe.app',
      phone: '+15550101001',
      passwordHash,
      isVerified: true,
    },
  });

  const teacher = await prisma.user.upsert({
    where: { email: 'teacher.demo@pickupsafe.app' },
    update: {},
    create: {
      role: 'CLASS_TEACHER',
      fullName: 'Ms. Ananya Rao',
      email: 'teacher.demo@pickupsafe.app',
      phone: '+15550101002',
      passwordHash,
      isVerified: true,
    },
  });

  const driver = await prisma.user.upsert({
    where: { email: 'driver.demo@pickupsafe.app' },
    update: {},
    create: {
      role: 'DRIVER',
      fullName: 'Ramesh Kumar',
      email: 'driver.demo@pickupsafe.app',
      phone: '+15550101003',
      passwordHash,
      isVerified: true,
    },
  });

  const child = await prisma.child.create({
    data: {
      parentId: parent.id,
      classTeacherId: teacher.id,
      fullName: 'Aarav Nair',
      classroomName: 'Grade 4 - Section B',
      gradeLevel: '4',
      emergencyNotes: 'Mild peanut allergy; EpiPen in front office.',
    },
  });

  const plan = await prisma.emergencyPickupPlan.create({
    data: {
      childId: child.id,
      createdByUserId: parent.id,
      defaultDriverId: driver.id,
      planName: 'Primary Emergency Pickup Plan',
      status: 'ACTIVE',
      pickupLocation: 'East Gate Safe Zone',
      specialInstructions: 'Call parent before releasing if weather alert is active.',
      requiresOtp: true,
    },
  });

  await prisma.authorizedPickup.create({
    data: {
      childId: child.id,
      planId: plan.id,
      addedByUserId: parent.id,
      fullName: 'Karthik Nair',
      relationship: 'Uncle',
      phone: '+15550101009',
      governmentIdLast4: '4821',
      isActive: true,
    },
  });

  const log = await prisma.pickupDropLog.create({
    data: {
      childId: child.id,
      planId: plan.id,
      requestedById: parent.id,
      driverId: driver.id,
      actionType: 'PICKUP',
      status: 'EN_ROUTE',
      reason: 'Scheduled early dismissal',
    },
  });

  await prisma.trackingEvent.create({
    data: {
      pickupLogId: log.id,
      actorUserId: driver.id,
      eventType: 'EN_ROUTE',
      latitude: 12.9716,
      longitude: 77.5946,
      notes: 'Departed depot on Route R-12',
    },
  });

  await prisma.safetyChecklist.create({
    data: {
      pickupLogId: log.id,
      completedById: teacher.id,
      itemKey: 'verify_id',
      itemLabel: 'Verify driver government ID & PIN',
      isChecked: false,
    },
  });

  await prisma.notificationHistory.create({
    data: {
      recipientId: parent.id,
      pickupLogId: log.id,
      channel: 'IN_APP',
      title: 'Driver En Route',
      body: 'Ramesh Kumar is en route to East Gate Safe Zone for Aarav Nair.',
      status: 'SENT',
      sentAt: new Date(),
    },
  });

  console.log('Seed completed successfully.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
