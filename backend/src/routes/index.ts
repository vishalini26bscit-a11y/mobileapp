import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { createCrudRouter } from './crudFactory';

const uuid = z.string().uuid();
const isoDate = z.coerce.date();

// 1. users
const userCreate = z.object({
  role: z.enum(['PARENT', 'CLASS_TEACHER', 'DRIVER', 'ADMIN']),
  fullName: z.string().min(1).max(150),
  email: z.string().email().max(255),
  phone: z.string().max(30).optional(),
  passwordHash: z.string().min(1),
  photoUrl: z.string().url().optional(),
  isVerified: z.boolean().optional(),
  isActive: z.boolean().optional(),
});

// 2. children
const childCreate = z.object({
  parentId: uuid,
  classTeacherId: uuid.optional().nullable(),
  fullName: z.string().min(1).max(150),
  dateOfBirth: isoDate.optional().nullable(),
  classroomName: z.string().max(100).optional(),
  gradeLevel: z.string().max(50).optional(),
  photoUrl: z.string().url().optional(),
  medicalNotes: z.string().optional(),
  emergencyNotes: z.string().optional(),
});

// 3. emergency_pickup_plans
const planCreate = z.object({
  childId: uuid,
  createdByUserId: uuid,
  defaultDriverId: uuid.optional().nullable(),
  planName: z.string().min(1).max(150),
  status: z.enum(['ACTIVE', 'PAUSED', 'ARCHIVED']).optional(),
  priorityOrder: z.number().int().min(1).optional(),
  pickupLocation: z.string().optional(),
  specialInstructions: z.string().optional(),
  requiresOtp: z.boolean().optional(),
});

// 4. authorized_pickups
const authorizedPickupCreate = z.object({
  childId: uuid,
  planId: uuid.optional().nullable(),
  addedByUserId: uuid,
  linkedUserId: uuid.optional().nullable(),
  fullName: z.string().min(1).max(150),
  relationship: z.string().min(1).max(80),
  phone: z.string().min(5).max(30),
  email: z.string().email().max(255).optional(),
  governmentIdLast4: z.string().length(4).optional(),
  photoUrl: z.string().url().optional(),
  isActive: z.boolean().optional(),
  validUntil: isoDate.optional().nullable(),
});

// 5. pickup_drop_logs
const pickupDropLogCreate = z.object({
  childId: uuid,
  planId: uuid.optional().nullable(),
  authorizedPickupId: uuid.optional().nullable(),
  requestedById: uuid,
  driverId: uuid.optional().nullable(),
  verifiedById: uuid.optional().nullable(),
  actionType: z.enum(['PICKUP', 'DROP_OFF']).optional(),
  status: z
    .enum(['REQUESTED', 'DRIVER_ASSIGNED', 'EN_ROUTE', 'ARRIVED', 'VERIFIED', 'COMPLETED', 'CANCELLED'])
    .optional(),
  reason: z.string().optional(),
  handoffCodeHash: z.string().optional(),
  codeExpiresAt: isoDate.optional().nullable(),
  verifiedAt: isoDate.optional().nullable(),
  completedAt: isoDate.optional().nullable(),
});

// 6. tracking_events
const trackingEventCreate = z.object({
  pickupLogId: uuid,
  actorUserId: uuid.optional().nullable(),
  eventType: z.enum([
    'GPS_UPDATE',
    'DISPATCH_ACCEPTED',
    'EN_ROUTE',
    'GEOFENCE_ARRIVAL',
    'MANUAL_ARRIVAL',
    'HANDOFF_VERIFIED',
    'CANCELLED',
  ]),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  heading: z.number().optional(),
  speedKmh: z.number().min(0).optional(),
  notes: z.string().optional(),
  recordedAt: isoDate.optional(),
});

// 7. safety_checklists
const safetyChecklistCreate = z.object({
  pickupLogId: uuid,
  completedById: uuid,
  itemKey: z.string().min(1).max(80),
  itemLabel: z.string().min(1).max(200),
  isChecked: z.boolean().optional(),
  checkedAt: isoDate.optional().nullable(),
  notes: z.string().optional(),
});

// 8. completed_trainings
const completedTrainingCreate = z.object({
  userId: uuid,
  trainingCode: z.string().min(1).max(80),
  trainingTitle: z.string().min(1).max(200),
  scorePercent: z.number().int().min(0).max(100).optional(),
  certificateUrl: z.string().url().optional(),
  completedAt: isoDate.optional(),
  expiresAt: isoDate.optional().nullable(),
});

// 9. notification_history
const notificationCreate = z.object({
  recipientId: uuid,
  pickupLogId: uuid.optional().nullable(),
  channel: z.enum(['PUSH', 'SMS', 'EMAIL', 'IN_APP']),
  title: z.string().min(1).max(200),
  body: z.string().min(1),
  status: z.enum(['PENDING', 'SENT', 'DELIVERED', 'FAILED']).optional(),
  errorMessage: z.string().optional(),
  sentAt: isoDate.optional().nullable(),
  readAt: isoDate.optional().nullable(),
});

export const apiRouter = Router();

apiRouter.use(
  '/users',
  createCrudRouter({
    delegate: prisma.user as never,
    createSchema: userCreate,
    updateSchema: userCreate.partial(),
  }),
);
apiRouter.use(
  '/children',
  createCrudRouter({
    delegate: prisma.child as never,
    createSchema: childCreate,
    updateSchema: childCreate.partial(),
  }),
);
apiRouter.use(
  '/emergency-pickup-plans',
  createCrudRouter({
    delegate: prisma.emergencyPickupPlan as never,
    createSchema: planCreate,
    updateSchema: planCreate.partial(),
  }),
);
apiRouter.use(
  '/authorized-pickups',
  createCrudRouter({
    delegate: prisma.authorizedPickup as never,
    createSchema: authorizedPickupCreate,
    updateSchema: authorizedPickupCreate.partial(),
  }),
);
apiRouter.use(
  '/pickup-drop-logs',
  createCrudRouter({
    delegate: prisma.pickupDropLog as never,
    createSchema: pickupDropLogCreate,
    updateSchema: pickupDropLogCreate.partial(),
  }),
);
apiRouter.use(
  '/tracking-events',
  createCrudRouter({
    delegate: prisma.trackingEvent as never,
    createSchema: trackingEventCreate,
    updateSchema: trackingEventCreate.partial(),
    idType: 'bigint',
    orderBy: { recordedAt: 'desc' },
  }),
);
apiRouter.use(
  '/safety-checklists',
  createCrudRouter({
    delegate: prisma.safetyChecklist as never,
    createSchema: safetyChecklistCreate,
    updateSchema: safetyChecklistCreate.partial(),
  }),
);
apiRouter.use(
  '/completed-trainings',
  createCrudRouter({
    delegate: prisma.completedTraining as never,
    createSchema: completedTrainingCreate,
    updateSchema: completedTrainingCreate.partial(),
  }),
);
apiRouter.use(
  '/notification-history',
  createCrudRouter({
    delegate: prisma.notificationHistory as never,
    createSchema: notificationCreate,
    updateSchema: notificationCreate.partial(),
  }),
);
