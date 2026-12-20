import { getChatGPTUser } from '../../chatgpt-auth';
import { getDb } from '../../../db';
import { networks } from '../../../db/schema';
import { eq, and } from 'drizzle-orm';
import { z } from 'zod';
const point = z.object({ id: z.string(), name: z.string().max(100), lat: z.number().min(-85).max(85), lng: z.number().min(-180).max(180), stop: z.number().min(0).max(60) });
const schema = z.object({ revision: z.number().int().min(0), data: z.object({ cities: z.array(z.object({ id: z.string(), name: z.string().min(1).max(100), lat: z.number().min(-85).max(85), lng: z.number().min(-180).max(180) })).max(200), routes: z.array(z.object({ id: z.string(), cityId: z.string(), name: z.string().min(1).max(100), code: z.string().min(1).max(20), color: z.string().regex(/^#[0-9a-f]{6}$/i), status: z.enum(['draft', 'active']), speed: z.number().min(1).max(120), nodes: z.array(point).max(1000) })).max(2000), transfer: z.number().min(0).max(60) }) });
export async function GET() { const u = await getChatGPTUser(); if (!u)
    return Response.json({ error: 'يرجى تسجيل الدخول' }, { status: 401 }); const rows = await getDb().select().from(networks).where(eq(networks.owner, u.userId)); return Response.json(rows[0] ? { data: JSON.parse(rows[0].data), revision: rows[0].revision } : { data: null, revision: 0 }); }
export async function PUT(req: Request) { const u = await getChatGPTUser(); if (!u)
    return Response.json({ error: 'يرجى تسجيل الدخول' }, { status: 401 }); if (req.headers.get('origin') && req.headers.get('origin') !== new URL(req.url).origin)
    return Response.json({ error: 'طلب غير مسموح' }, { status: 403 }); try {
    const p = schema.parse(await req.json());
    const ids = new Set(p.data.cities.map(c => c.id));
    if (ids.size !== p.data.cities.length || new Set(p.data.routes.map(r => r.id)).size !== p.data.routes.length || p.data.routes.some(r => !ids.has(r.cityId) || (r.status === 'active' && r.nodes.length < 2)))
        return Response.json({ error: 'تحقق من المدن ونقاط المسارات النشطة' }, { status: 400 });
    const db = getDb();
    let changed;
    if (p.revision === 0)
        changed = await db.insert(networks).values({ owner: u.userId, data: JSON.stringify(p.data), revision: 1 }).onConflictDoNothing().returning();
    else
        changed = await db.update(networks).set({ data: JSON.stringify(p.data), revision: p.revision + 1 }).where(and(eq(networks.owner, u.userId), eq(networks.revision, p.revision))).returning();
    if (!changed.length)
        return Response.json({ error: 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.' }, { status: 409 });
    return Response.json({ revision: p.revision + 1 });
}
catch {
    return Response.json({ error: 'تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة' }, { status: 400 });
} }
