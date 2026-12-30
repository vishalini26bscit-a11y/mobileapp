import { NextFunction, Request, Response, Router } from 'express';
import { ZodTypeAny } from 'zod';
import { AppError } from '../lib/errors';
import { validateBody } from '../middleware/validate';

interface PrismaDelegate {
  findMany(args?: Record<string, unknown>): Promise<unknown[]>;
  findUnique(args: { where: { id: string | bigint } }): Promise<unknown | null>;
  create(args: { data: Record<string, unknown> }): Promise<unknown>;
  update(args: { where: { id: string | bigint }; data: Record<string, unknown> }): Promise<unknown>;
  delete(args: { where: { id: string | bigint } }): Promise<unknown>;
}

interface CrudOptions {
  delegate: PrismaDelegate;
  createSchema: ZodTypeAny;
  updateSchema: ZodTypeAny;
  idType?: 'uuid' | 'bigint';
  orderBy?: Record<string, 'asc' | 'desc'>;
}

const asyncHandler =
  (fn: (req: Request, res: Response) => Promise<void>) =>
  (req: Request, res: Response, next: NextFunction): void => {
    fn(req, res).catch(next);
  };

function parseId(raw: string, idType: 'uuid' | 'bigint'): string | bigint {
  if (idType === 'bigint') {
    if (!/^\d+$/.test(raw)) throw new AppError(400, 'Invalid numeric ID');
    return BigInt(raw);
  }
  return raw;
}

export function createCrudRouter(options: CrudOptions): Router {
  const { delegate, createSchema, updateSchema, idType = 'uuid', orderBy = { createdAt: 'desc' } } = options;
  const router = Router();

  // LIST
  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const limit = Math.min(Number(req.query.limit ?? 50) || 50, 200);
      const offset = Math.max(Number(req.query.offset ?? 0) || 0, 0);
      const items = await delegate.findMany({ take: limit, skip: offset, orderBy });
      res.json({ data: items, pagination: { limit, offset, count: items.length } });
    }),
  );

  // GET BY ID
  router.get(
    '/:id',
    asyncHandler(async (req, res) => {
      const id = parseId(req.params.id, idType);
      const item = await delegate.findUnique({ where: { id } });
      if (!item) throw new AppError(404, 'Record not found');
      res.json({ data: item });
    }),
  );

  // CREATE
  router.post(
    '/',
    validateBody(createSchema),
    asyncHandler(async (req, res) => {
      const created = await delegate.create({ data: req.body });
      res.status(201).json({ data: created });
    }),
  );

  // UPDATE (PATCH)
  router.patch(
    '/:id',
    validateBody(updateSchema),
    asyncHandler(async (req, res) => {
      const id = parseId(req.params.id, idType);
      const updated = await delegate.update({ where: { id }, data: req.body });
      res.json({ data: updated });
    }),
  );

  // DELETE
  router.delete(
    '/:id',
    asyncHandler(async (req, res) => {
      const id = parseId(req.params.id, idType);
      await delegate.delete({ where: { id } });
      res.status(204).send();
    }),
  );

  return router;
}
