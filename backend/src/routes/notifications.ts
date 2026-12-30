import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { validateBody } from '../middleware/validate';
import { dispatchThreeWayNotification } from '../services/notificationEngine';

export const notificationsRouter = Router();

const dispatchSchema = z.object({
  pickupLogId: z.string().uuid(),
  childId: z.string().uuid(),
  status: z.string().min(1),
  handlerName: z.string().min(1),
  checkpoint: z.string().optional(),
  verificationPin: z.string().optional(),
  channels: z.array(z.enum(['PUSH', 'SMS', 'EMAIL', 'IN_APP'])).optional(),
});

notificationsRouter.post('/dispatch', validateBody(dispatchSchema), async (req, res, next) => {
  try {
    const result = await dispatchThreeWayNotification(req.body);
    res.status(201).json({ data: result });
  } catch (err) {
    next(err);
  }
});

notificationsRouter.patch('/:id/read', async (req, res, next) => {
  try {
    const updated = await prisma.notificationHistory.update({
      where: { id: req.params.id },
      data: { readAt: new Date(), status: 'DELIVERED' },
    });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});

notificationsRouter.patch('/:id/acknowledge', async (req, res, next) => {
  try {
    const updated = await prisma.notificationHistory.update({
      where: { id: req.params.id },
      data: { readAt: new Date(), status: 'DELIVERED' },
    });
    res.json({ data: updated, acknowledged: true });
  } catch (err) {
    next(err);
  }
});
