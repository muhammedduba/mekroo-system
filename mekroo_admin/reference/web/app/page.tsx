'use client';
import React, { useState, useEffect, useRef } from 'react';
import { Route, MapPin, Building2, Settings, Plus, Search, ArrowUpRight, ChevronLeft, BusFront, Clock, Save, Eye, Trash2, ArrowUp, ArrowDown, LocateFixed, Minus, Check, Download, X, GripVertical, MousePointer2, Layers, PanelRightClose, LayoutDashboard, Pencil } from 'lucide-react';
type Point = {
    id: string;
    name: string;
    lat: number;
    lng: number;
    stop: number;
};
type City = {
    id: string;
    name: string;
    lat: number;
    lng: number;
};
type Line = {
    id: string;
    cityId: string;
    name: string;
    code: string;
    color: string;
    status: 'draft' | 'active';
    speed: number;
    nodes: Point[];
};
type Data = {
    cities: City[];
    routes: Line[];
    transfer: number;
};
const uid = () => crypto.randomUUID();
const demo: Data = { cities: [{ id: 'aleppo', name: 'حلب', lat: 36.205, lng: 37.138 }, { id: 'damascus', name: 'دمشق', lat: 33.5138, lng: 36.2765 }], routes: [{ id: 'a1', cityId: 'aleppo', name: 'دائري شمالي', code: 'A/1', color: '#34a853', status: 'draft', speed: 20, nodes: [['ساحة الجامعة', 36.2087, 37.115], ['أدونيس', 36.212, 37.125], ['الفيض', 36.207, 37.135], ['بستان القصر', 36.193, 37.144], ['الجلوم', 36.197, 37.154], ['ساحة سعدالله', 36.213, 37.148], ['مشفى الرازي', 36.219, 37.131]].map((p, i) => ({ id: 'p' + i, name: p[0] as string, lat: p[1] as number, lng: p[2] as number, stop: 0.5 })) }, { id: 'a6', cityId: 'aleppo', name: 'باص القلعة', code: 'A/6', color: '#32ade6', status: 'draft', speed: 18, nodes: [['ساحة الجامعة', 36.2087, 37.115], ['باب جنين', 36.201, 37.15], ['سبع بحرات', 36.205, 37.158], ['قلعة حلب', 36.199, 37.162]].map((p, i) => ({ id: 'q' + i, name: p[0] as string, lat: p[1] as number, lng: p[2] as number, stop: 0.5 })) }], transfer: 3 };
function km(ps: Point[]) { return ps.slice(1).reduce((a, p, i) => { const q = ps[i], r = Math.PI / 180, dlat = (p.lat - q.lat) * r, dlng = (p.lng - q.lng) * r; return a + 6371 * 2 * Math.asin(Math.sqrt(Math.sin(dlat / 2) ** 2 + Math.cos(q.lat * r) * Math.cos(p.lat * r) * Math.sin(dlng / 2) ** 2)); }, 0); }
const project = (lat: number, lng: number, z: number) => { const s = 256 * 2 ** z; return { x: (lng + 180) / 360 * s, y: (1 - Math.asinh(Math.tan(Math.max(-85, Math.min(85, lat)) * Math.PI / 180)) / Math.PI) / 2 * s }; };
const unproject = (x: number, y: number, z: number) => { const s = 256 * 2 ** z; return { lng: x / s * 360 - 180, lat: Math.atan(Math.sinh(Math.PI * (1 - 2 * y / s))) * 180 / Math.PI }; };
function MapCanvas({ city, line, add, onAdd, onMove, focus, editable = true }: {
    editable?: boolean;
    city: City;
    line?: Line;
    add: boolean;
    onAdd: (lat: number, lng: number) => void;
    onMove: (id: string, lat: number, lng: number) => void;
    focus: number;
}) {
    const host = useRef<HTMLDivElement>(null), [size, S] = useState({ w: 800, h: 600 }), [z, Z] = useState(14), [center, C] = useState({ lat: city.lat, lng: city.lng }), [failed, F] = useState(false);
    const drag = useRef<any>(null);
    useEffect(() => { const o = new ResizeObserver(e => S({ w: e[0].contentRect.width, h: e[0].contentRect.height })); if (host.current)
        o.observe(host.current); return () => o.disconnect(); }, []);
    useEffect(() => { C({ lat: city.lat, lng: city.lng }); Z(14); }, [city.id, focus]);
    const c = project(center.lat, center.lng, z), left = c.x - size.w / 2, top = c.y - size.h / 2;
    const tiles = [];
    for (let x = Math.floor(left / 256); x <= Math.floor((left + size.w) / 256); x++)
        for (let y = Math.floor(top / 256); y <= Math.floor((top + size.h) / 256); y++)
            tiles.push({ x, y });
    const toPoint = (e: React.PointerEvent) => { const b = host.current!.getBoundingClientRect(); return unproject(left + e.clientX - b.left, top + e.clientY - b.top, z); };
    return <div className={'map ' + (add ? 'adding' : '')} ref={host} onPointerDown={e => { if ((e.target as HTMLElement).closest('button,a'))
        return; e.currentTarget.setPointerCapture(e.pointerId); drag.current = { x: e.clientX, y: e.clientY, cx: c.x, cy: c.y, id: (e.target as HTMLElement).closest('[data-node]')?.getAttribute('data-node'), moved: false }; }} onPointerMove={e => { const d = drag.current; if (!d)
        return; if (Math.abs(e.clientX - d.x) + Math.abs(e.clientY - d.y) > 4)
        d.moved = true; if (d.id) {
        if (editable) {
            const p = toPoint(e);
            onMove(d.id, p.lat, p.lng);
        }
    }
    else if (d.moved)
        C(unproject(d.cx - (e.clientX - d.x), d.cy - (e.clientY - d.y), z)); }} onPointerUp={e => { const d = drag.current; if (d && !d.moved && !d.id && add) {
        const p = toPoint(e);
        onAdd(p.lat, p.lng);
    } drag.current = null; }} onPointerCancel={() => drag.current = null}>
    <div className="tiles">{tiles.map(t => <img alt="" draggable={false} key={`${z}/${t.x}/${t.y}`} src={`https://tile.openstreetmap.org/${z}/${t.x}/${t.y}.png`} onError={() => F(true)} style={{ left: t.x * 256 - left, top: t.y * 256 - top }}/>)}</div><svg className="route-svg"><polyline points={line?.nodes.map(p => { const a = project(p.lat, p.lng, z); return `${a.x - left},${a.y - top}`; }).join(' ')} fill="none" stroke="white" strokeWidth="9" strokeLinejoin="round"/><polyline points={line?.nodes.map(p => { const a = project(p.lat, p.lng, z); return `${a.x - left},${a.y - top}`; }).join(' ')} fill="none" stroke={line?.color} strokeWidth="5" strokeLinejoin="round"/></svg>{line?.nodes.map((p, i) => { const a = project(p.lat, p.lng, z); return <div key={p.id} data-node={p.id} className="pin" title={editable ? `${p.name} — اسحب لتعديل الموقع` : p.name} style={{ left: a.x - left, top: a.y - top, borderColor: line.color, color: line.color }}>{i + 1}{(i === 0 || i === line.nodes.length - 1) && <span>{p.name}</span>}</div>; })}<div className="map-label"><span className="live-dot"/> {city.name} <span> / </span> خريطة المسار</div><div className="map-tools"><button title="تكبير" onClick={() => Z(Math.min(18, z + 1))}><Plus size={19}/></button><button title="تصغير" onClick={() => Z(Math.max(5, z - 1))}><Minus size={19}/></button><button title="توسيط المدينة" onClick={() => { C(city); Z(14); }}><LocateFixed size={19}/></button></div><div className="map-note"><MousePointer2 size={15}/>{add ? 'انقر على الخريطة لإضافة نقطة جديدة' : editable ? 'اسحب الخريطة للتنقل • اسحب النقاط لتعديلها' : 'اسحب الخريطة للتنقل واستعراض المسار'}</div>{failed && <div className="map-error">تعذر تحميل بعض أجزاء الخريطة. تحقق من الاتصال بالإنترنت.</div>}<a className="attribution" href="https://www.openstreetmap.org/copyright" target="_blank" rel="noreferrer">© OpenStreetMap contributors</a></div>;
}
export default function Home() {
    const [data, D] = useState<Data>(demo), [revision, V] = useState(0), [loaded, L] = useState(false), [error, E] = useState(''), [dirty, Q] = useState(false), [saving, B] = useState(false), [tab, T] = useState('dashboard'), [cityId, C] = useState('aleppo'), [selected, A] = useState('a1'), [search, H] = useState(''), [add, J] = useState(false), [focus, F] = useState(0), [preview, P] = useState(false), [toast, U] = useState(''), [modal, M] = useState<'city' | 'route' | null>(null);
    const city = data.cities.find(c => c.id === cityId) || data.cities[0];
    const line = data.routes.find(r => r.id === selected && r.cityId === city?.id);
    const routes = data.routes.filter(r => r.cityId === city?.id && (r.name + ' ' + r.code).includes(search));
    useEffect(() => { fetch('/api/network').then(async (r) => { const j: any = await r.json(); if (!r.ok)
        throw Error(j.error || 'تعذر تحميل البيانات'); if (j.data) {
        D(j.data);
        C(j.data.cities[0]?.id);
        A(j.data.routes[0]?.id);
    } V(j.revision); L(true); }).catch(e => E(e.message)); }, []);
    useEffect(() => { const fn = (e: BeforeUnloadEvent) => { if (dirty) {
        e.preventDefault();
        e.returnValue = '';
    } }; window.addEventListener('beforeunload', fn); return () => window.removeEventListener('beforeunload', fn); }, [dirty]);
    useEffect(() => { if (toast) {
        const t = setTimeout(() => U(''), 4000);
        return () => clearTimeout(t);
    } }, [toast]);
    const mutate = (fn: (d: Data) => Data) => { D(fn); Q(true); };
    const update = (patch: Partial<Line>) => mutate(d => ({ ...d, routes: d.routes.map(r => r.id === line?.id ? { ...r, ...patch } : r) }));
    const save = async () => { B(true); E(''); try {
        const r = await fetch('/api/network', { method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ data, revision }) });
        const j: any = await r.json();
        if (!r.ok)
            throw Error(j.error);
        V(j.revision);
        Q(false);
        U('تم حفظ شبكة المسارات بنجاح');
    }
    catch (e: any) {
        E(e.message);
    }
    finally {
        B(false);
    } };
    const exportData = () => { const blob = new Blob([JSON.stringify({ version: 1, ...data }, null, 2)], { type: 'application/json' }); const u = URL.createObjectURL(blob), a = document.createElement('a'); a.href = u; a.download = 'mekroo-network.json'; a.click(); URL.revokeObjectURL(u); };
    const reorder = (i: number, step: number) => { if (!line)
        return; const n = [...line.nodes]; [n[i], n[i + step]] = [n[i + step], n[i]]; update({ nodes: n }); };
    const minutes = line ? Math.ceil(km(line.nodes) / line.speed * 60 + line.nodes.reduce((s, p) => s + p.stop, 0)) : 0;
    return <div className="app"><aside className="sidebar"><a className="brand" href="#"><span className="brand-icon"><BusFront /></span><b>مكــروو<span>لوحة التحكم</span></b></a><div className="workspace"><span className="workspace-icon">م</span><div>إدارة شبكة النقل<small>مساحة العمل الرئيسية</small></div><ChevronLeft size={16}/></div><p className="nav-label">مساحة الإدارة</p><nav>{[[LayoutDashboard, 'dashboard', 'الرئيسية'], [Route, 'routes', 'المسارات'], [Building2, 'cities', 'المدن'], [Settings, 'settings', 'إعدادات الرحلات']].map(([Icon, id, label]: any) => <button key={id} className={tab === id || (tab === 'edit' && id === 'routes') ? 'active' : ''} onClick={() => T(id)}><Icon size={20}/>{label}{tab === id && <span className="nav-dot"/>}</button>)}</nav><div className="side-tip"><Layers size={22}/><b>شبكة أوضح، رحلة أسهل</b><p>كل نقطة تضيفها تساعد المستخدم في الوصول إلى وجهته.</p><a href="https://www.figma.com/design/LSbCIDAo0Q4w7dFb6x82zT/Mekroo" target="_blank">عرض تصميم التطبيق <ArrowUpRight size={15}/></a></div><div className="profile"><span>م</span><div>مدير الشبكة<small>مساحة خاصة وآمنة</small></div><span className="live-dot"/></div></aside><main><header><div className="breadcrumb">مساحة العمل <ChevronLeft size={14}/> <b>{tab === 'dashboard' ? 'الرئيسية' : tab === 'edit' ? 'تعديل المسار' : tab === 'routes' ? 'المسارات' : tab === 'cities' ? 'المدن' : 'إعدادات الرحلات'}</b></div><div className="header-end"><span className={'save-state ' + (dirty ? 'unsaved' : '')}><i />{dirty ? 'تغييرات غير محفوظة' : revision ? 'كل التغييرات محفوظة' : 'نسخة أولية'}</span><span className="avatar">م</span></div></header><div className="content"><div className="page-heading"><div><div className="eyebrow">MEKROO NETWORK</div><h1>{tab === 'dashboard' ? 'نظرة شاملة على الشبكة' : tab === 'edit' ? 'تعديل المسار' : tab === 'routes' ? 'استعراض المسارات' : tab === 'cities' ? 'مدن تربطها شبكة واحدة' : 'إعدادات تقدير الرحلات'}</h1><p>{tab === 'dashboard' ? 'كل ما تحتاج معرفته عن مدنك ومساراتك في مكان واحد.' : tab === 'edit' ? 'ارسم الطريق ورتّب النقاط من الانطلاق في الأسفل إلى الوصول في الأعلى.' : tab === 'routes' ? 'استعرض الخطوط وتفاصيل الرحلة، ثم افتح المسار لتعديله.' : tab === 'cities' ? 'أضف المدن وحدّد مركز الخريطة لكل مدينة.' : 'اضبط افتراضات الوقت المستخدمة في تخطيط الرحلة.'}</p></div><div className="actions"><button className="button" onClick={exportData}><Download size={17}/>تصدير البيانات</button><button className="button primary" onClick={save} disabled={!loaded || saving}><Save size={17}/>{saving ? 'جارٍ الحفظ…' : 'حفظ التغييرات'}</button></div></div>{error && <div role="alert" className="error">{error} {!loaded && <a href="/signin-with-chatgpt?return_to=/" target="_top">تسجيل الدخول</a>}</div>}{revision === 0 && <div className="sample"><span>نسخة توضيحية</span> أسماء الخطوط مستمدة من التصميم، والإحداثيات تقريبية للمراجعة. لا تُعتمد قبل تدقيقها.</div>}{tab === 'dashboard' && <><div className="stats"><div><span className="stat-icon green"><Route /></span><section><small>إجمالي المسارات</small><strong>{data.routes.length}<em>خطوط النقل</em></strong></section></div><div><span className="stat-icon blue"><Building2 /></span><section><small>المدن المضافة</small><strong>{data.cities.length}<em>مدن ضمن الشبكة</em></strong></section></div><div><span className="stat-icon purple"><MapPin /></span><section><small>نقاط المسارات</small><strong>{data.routes.reduce((s, r) => s + r.nodes.length, 0)}<em>نقطة على الخريطة</em></strong></section></div><div><span className="stat-icon amber"><Check /></span><section><small>المسارات النشطة</small><strong>{data.routes.filter(r => r.status === 'active').length}<em>جاهزة للاستخدام</em></strong></section></div></div><NetworkCharts data={data} onRoutes={() => T('routes')}/></>}
    {(tab === 'routes' || tab === 'edit') && city && <><div className="toolbar">{tab === 'edit' ? <button className="button" onClick={() => { T('routes'); J(false); }}><ArrowUpRight size={17}/>العودة إلى عرض المسارات</button> : <div className="city-select"><Building2 size={18}/><select aria-label="اختر المدينة" value={city.id} onChange={e => { C(e.target.value); A(data.routes.find(r => r.cityId === e.target.value)?.id || ''); J(false); }}>{data.cities.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}</select><span>{routes.length} مسارات</span></div>}{tab === 'routes' ? <div className="actions"><label className="search"><Search size={16}/><input placeholder="ابحث عن اسم أو رمز المسار…" value={search} onChange={e => H(e.target.value)}/></label><button className="button primary" onClick={() => M('route')}><Plus size={18}/>مسار جديد</button></div> : <span className="edit-indicator">التعديلات تبقى مسودة حتى الضغط على حفظ التغييرات</span>}</div><div className={'editor ' + (tab === 'edit' ? 'edit-screen' : 'view-screen')}>{tab === 'routes' && <div className="route-list"><div className="list-heading">مسارات {city.name}<span>{routes.length}</span></div>{routes.map(r => <button className={'route-card ' + (line?.id === r.id ? 'selected' : '')} key={r.id} onClick={() => { A(r.id); J(false); }}><span className="route-bus" style={{ background: r.color + '15', color: r.color }}><BusFront size={22}/></span><div><b>{r.name}</b><small>{r.nodes.length} نقاط <i /> {Math.ceil(km(r.nodes) / r.speed * 60 + r.nodes.reduce((s, p) => s + p.stop, 0))} دقيقة تقريبًا</small></div><span className="code" style={{ color: r.color }}>{r.code}</span><span className={'status ' + r.status}>{r.status === 'active' ? 'نشط' : 'مسودة'}</span></button>)}{!routes.length && <p className="empty">لا توجد مسارات. أضف مسارًا جديدًا أو غيّر البحث.</p>}<div className="list-footer"><span className="live-dot"/> ألوان مطابقة لخطوط التطبيق</div></div>}<div className="map-area"><MapCanvas city={city} line={line} add={tab === 'edit' && add} editable={tab === 'edit'} focus={focus} onAdd={(lat, lng) => line && update({ nodes: [...line.nodes, { id: uid(), name: `نقطة ${line.nodes.length + 1}`, lat, lng, stop: 0.5 }] })} onMove={(id, lat, lng) => line && update({ nodes: line.nodes.map(n => n.id === id ? { ...n, lat, lng } : n) })}/>{line && <div className="map-bottom"><div><span className="route-bus" style={{ color: line.color, background: line.color + '16' }}><BusFront size={21}/></span><b>{line.name}<small>{line.code} · {line.nodes.length} نقاط</small></b></div><div><span><Clock size={16}/>{minutes} دقيقة</span><span>{km(line.nodes).toFixed(1)} كم</span></div><button className="button" onClick={() => P(true)}><Eye size={16}/>معاينة</button></div>}</div><div className="details">{line ? tab === 'routes' ? <><div className="details-heading"><b>ملخص المسار</b><span className={'read-status ' + line.status}>{line.status === 'active' ? 'نشط' : 'مسودة'}</span></div><h2 className="route-title">{line.name}</h2><div className="route-summary"><span>رمز الخط<b style={{ color: line.color }}>{line.code}</b></span><span>الوقت المتوقع<b>{minutes} دقيقة</b></span><span>المسافة التقريبية<b>{km(line.nodes).toFixed(1)} كم</b></span><span>عدد النقاط<b>{line.nodes.length}</b></span></div><button className="button primary edit-route-button" onClick={() => { T('edit'); J(false); }}><Pencil size={16}/>تعديل المسار</button><div className="points-heading"><b>تسلسل نقاط المسار</b><ArrowUp size={16}/></div><p className="hint">الانطلاق من الأسفل، والوصول في الأعلى.</p><div className="read-points">{[...line.nodes].reverse().map((p, index) => <div className="read-point" key={p.id}><span style={{ borderColor: line.color, color: line.color }}>{line.nodes.length - index}</span><div><b>{p.name}</b><small>{index === line.nodes.length - 1 ? 'نقطة الانطلاق' : index === 0 ? 'نقطة الوصول' : 'نقطة مرور'}</small></div></div>)}</div>{!line.nodes.length && <p className="empty">لم تضف نقاطًا لهذا المسار بعد.</p>}</> : <><div className="details-heading"><b>تفاصيل المسار</b><button className="icon-button danger" title="حذف المسار" onClick={() => { if (confirm('حذف هذا المسار وجميع نقاطه؟')) {
        mutate(d => ({ ...d, routes: d.routes.filter(r => r.id !== line.id) }));
        A('');
    } }}><Trash2 size={16}/></button></div><label>اسم المسار<input value={line.name} onChange={e => update({ name: e.target.value })}/></label><div className="two-col"><label>رمز المسار<input dir="ltr" value={line.code} onChange={e => update({ code: e.target.value })}/></label><label>لون الخط<input type="color" value={line.color} onChange={e => update({ color: e.target.value })}/></label></div><div className="two-col"><label>الحالة<select value={line.status} onChange={e => { if (e.target.value === 'active' && line.nodes.length < 2) {
        U('أضف نقطتين على الأقل لتفعيل المسار');
        return;
    } update({ status: e.target.value as any }); }}><option value="draft">مسودة</option><option value="active">نشط</option></select></label><label>السرعة (كم/س)<input type="number" min="1" max="120" value={line.speed} onChange={e => update({ speed: Math.max(1, Math.min(120, Number(e.target.value))) })}/></label></div><div className="points-heading"><b>نقاط المسار <span>{line.nodes.length}</span></b><button className={'button small ' + (add ? 'primary' : '')} onClick={() => J(!add)}>{add ? <Check size={15}/> : <Plus size={15}/>} {add ? 'إنهاء الإضافة' : 'إضافة نقطة'}</button></div><p className="hint">{add ? 'انقر على الخريطة بالترتيب المطلوب.' : 'الانطلاق في الأسفل. حرّك النقاط بالأسهم لتغيير ترتيب الرحلة.'}</p><div className="points bottom-up">{line.nodes.map((p, i) => <div className="point" key={p.id}><div className="point-top"><span className="point-index" style={{ color: line.color }}>{i + 1}</span><input aria-label="اسم النقطة" value={p.name} onChange={e => update({ nodes: line.nodes.map(n => n.id === p.id ? { ...n, name: e.target.value } : n) })}/><button title="حذف النقطة" className="icon-button" onClick={() => update({ nodes: line.nodes.filter(n => n.id !== p.id), status: line.nodes.length <= 2 ? 'draft' : line.status })}><X size={14}/></button></div><div className="point-meta"><span>{i === 0 ? 'نقطة الانطلاق' : i === line.nodes.length - 1 ? 'نقطة الوصول' : 'نقطة مرور'}</span><button title="تحريك لأعلى" disabled={i === line.nodes.length - 1} onClick={() => reorder(i, 1)}><ArrowUp size={13}/></button><button title="تحريك لأسفل" disabled={i === 0} onClick={() => reorder(i, -1)}><ArrowDown size={13}/></button></div><details><summary>الإحداثيات ومدة التوقف</summary><div className="two-col">{(['lat', 'lng'] as const).map(k => <label key={k}>{k === 'lat' ? 'خط العرض' : 'خط الطول'}<input type="number" step="0.00001" value={p[k]} onChange={e => update({ nodes: line.nodes.map(n => n.id === p.id ? { ...n, [k]: Math.max(k === 'lat' ? -85 : -180, Math.min(k === 'lat' ? 85 : 180, Number(e.target.value))) } : n) })}/></label>)}</div><label>التوقف (دقيقة)<input type="number" min="0" step="0.5" value={p.stop} onChange={e => update({ nodes: line.nodes.map(n => n.id === p.id ? { ...n, stop: Math.max(0, Math.min(60, Number(e.target.value))) } : n) })}/></label></details></div>)}</div><div className="estimate-note"><Clock size={15}/><p>التقدير يعتمد على المسافة بين النقاط والسرعة والتوقفات. أضف نقاطًا عند المنعطفات لمطابقة الشوارع.</p></div></> : <div className="empty"><MapPin /><p>اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم.</p></div>}</div></div></>}
    {tab === 'cities' && <div className="panel"><div className="panel-heading"><h2>المدن</h2><button className="button primary" onClick={() => M('city')}><Plus size={18}/>إضافة مدينة</button></div><table><thead><tr><th>المدينة</th><th>عدد المسارات</th><th>مركز الخريطة</th><th>إدارة</th></tr></thead><tbody>{data.cities.map(c => <tr key={c.id}><td><input aria-label="اسم المدينة" value={c.name} onChange={e => mutate(d => ({ ...d, cities: d.cities.map(x => x.id === c.id ? { ...x, name: e.target.value } : x) }))}/></td><td>{data.routes.filter(r => r.cityId === c.id).length}</td><td><div className="two-col">{(['lat', 'lng'] as const).map(k => <label key={k}>{k === 'lat' ? 'خط العرض' : 'خط الطول'}<input type="number" step="0.0001" value={c[k]} onChange={e => mutate(d => ({ ...d, cities: d.cities.map(x => x.id === c.id ? { ...x, [k]: Math.max(k === 'lat' ? -85 : -180, Math.min(k === 'lat' ? 85 : 180, Number(e.target.value))) } : x) }))}/></label>)}</div></td><td><button className="button" onClick={() => { C(c.id); A(data.routes.find(r => r.cityId === c.id)?.id || ''); T('routes'); }}>عرض المسارات<ChevronLeft size={14}/></button><button className="icon-button danger" title="حذف المدينة" onClick={() => { if (data.routes.some(r => r.cityId === c.id)) {
        U('احذف مسارات المدينة أولًا');
        return;
    } if (data.cities.length === 1) {
        U('يجب الإبقاء على مدينة واحدة');
        return;
    } if (confirm('حذف المدينة؟'))
        mutate(d => ({ ...d, cities: d.cities.filter(x => x.id !== c.id) })); }}><Trash2 size={16}/></button></td></tr>)}</tbody></table></div>}
    {tab === 'settings' && <div className="panel settings"><h2>وقت التبديل بين الخطوط</h2><p>قيمة افتراضية لتطبيق المسارات عند الانتقال من خط إلى آخر.</p><label>مدة التبديل (بالدقائق)<input type="number" min="0" max="60" value={data.transfer} onChange={e => mutate(d => ({ ...d, transfer: Number(e.target.value) }))}/></label><div className="info-box"><h3>كيف يُحسب الوقت؟</h3><p>وقت المسار = المسافة بين النقاط ÷ متوسط السرعة + مجموع أوقات التوقف.</p><p>تُصدّر مدة التبديل مع البيانات، ولا تضاف إلى وقت الخط الواحد.</p></div><h3>الربط مع تطبيق الموبايل</h3><p>يمكن تصدير المدن والمسارات والنقاط بصيغة JSON. هذه اللوحة مستقلة حاليًا؛ يلزم ربطها بخادم التطبيق لعرض التعديلات للمستخدمين.</p><button className="button" onClick={exportData}><Download size={17}/>تصدير شبكة المسارات</button></div>}
    <footer>مكروو — إدارة شبكة النقل <span>صُممت لتجعل التنقل أقرب للجميع</span></footer></div></main>{toast && <div role="status" className="toast"><Check size={18}/>{toast}</div>}{modal && <div className="overlay"><form className="modal" onSubmit={e => { e.preventDefault(); const f = new FormData(e.currentTarget), name = String(f.get('name')).trim(); if (!name)
        return; if (modal === 'city') {
        const c = { id: uid(), name, lat: Number(f.get('lat')), lng: Number(f.get('lng')) };
        mutate(d => ({ ...d, cities: [...d.cities, c] }));
        C(c.id);
    }
    else {
        const r: Line = { id: uid(), cityId: city.id, name, code: String(f.get('code')).trim(), color: '#34a853', status: 'draft', speed: 20, nodes: [] };
        mutate(d => ({ ...d, routes: [...d.routes, r] }));
        A(r.id);
        H('');
        J(true);
        T('edit');
    } M(null); }}><div className="panel-heading"><h2>{modal === 'city' ? 'إضافة مدينة' : 'إضافة مسار جديد'}</h2><button type="button" className="icon-button" onClick={() => M(null)}><X /></button></div><label>{modal === 'city' ? 'اسم المدينة' : 'اسم المسار'}<input autoFocus name="name" required maxLength={100} placeholder={modal === 'city' ? 'مثال: حمص' : 'مثال: دائري جنوبي'}/></label>{modal === 'route' ? <label>رمز المسار<input name="code" dir="ltr" required maxLength={20} placeholder="A/2"/></label> : <div className="two-col"><label>خط العرض<input name="lat" type="number" step="any" required min="-85" max="85" defaultValue="34.73"/></label><label>خط الطول<input name="lng" type="number" step="any" required min="-180" max="180" defaultValue="36.71"/></label></div>}<button className="button primary">إنشاء {modal === 'city' ? 'المدينة' : 'المسار'}</button></form></div>}{preview && line && <div className="overlay" onClick={() => P(false)}><div className="phone" onClick={e => e.stopPropagation()}><div className="phone-top"><b>9:41</b><button className="icon-button" onClick={() => P(false)}><X /></button></div><div className="phone-map"><MapCanvas city={city} line={line} add={false} editable={false} focus={0} onAdd={() => { }} onMove={() => { }}/></div><div className="phone-sheet"><h2 style={{ color: line.color }}><BusFront /> {line.name}<span>{line.code}</span></h2><p>{minutes} دقيقة تقريبًا · {km(line.nodes).toFixed(1)} كم</p>{[...line.nodes].reverse().map((n, i) => <div key={n.id} className="preview-point"><i style={{ background: line.color }}/>{n.name}{i === line.nodes.length - 1 && <small>الانطلاق</small>}{i === 0 && <small>الوصول</small>}</div>)}<small>معاينة بيانات المسار — ليست رحلة محسوبة بين وجهتين</small></div></div></div>}</div>;
}
function NetworkCharts({ data, onRoutes }: {
    data: Data;
    onRoutes: () => void;
}) {
    const active = data.routes.filter(r => r.status === 'active').length, total = data.routes.length, ratio = total ? active / total : 0;
    const counts = data.cities.map(c => ({ ...c, count: data.routes.filter(r => r.cityId === c.id).length }));
    const max = Math.max(1, ...counts.map(c => c.count));
    const durations = data.routes.map(r => ({ ...r, minutes: Math.ceil(km(r.nodes) / r.speed * 60 + r.nodes.reduce((s, n) => s + n.stop, 0)) })).sort((a, b) => b.minutes - a.minutes).slice(0, 6);
    const maxTime = Math.max(1, ...durations.map(r => r.minutes));
    return <><div className="dashboard-grid"><section className="chart-panel"><div className="chart-heading"><div><h2>توزيع المسارات على المدن</h2><p>عدد الخطوط المضافة لكل مدينة</p></div><Building2 size={20}/></div><div className="bar-chart" role="img" aria-label={counts.map(c => `${c.name}: ${c.count} مسارات`).join('، ')}>{counts.map(c => <div className="bar-row" key={c.id}><span>{c.name}</span><div className="bar-track"><div className="bar-fill" style={{ width: `${c.count / max * 100}%` }}/></div><strong>{c.count}</strong></div>)}</div><div className="chart-caption">إجمالي المدن: {data.cities.length} • جميع حالات المسارات</div></section><section className="chart-panel"><div className="chart-heading"><div><h2>جاهزية الشبكة</h2><p>المسارات النشطة مقابل المسودات</p></div><Check size={20}/></div><div className="donut-wrap"><div className="donut" role="img" aria-label={`${active} مسارات نشطة و${total - active} مسودات`} style={{ background: total ? `conic-gradient(#34a853 0 ${ratio * 100}%, #e7ede9 ${ratio * 100}% 100%)` : '#e7ede9' }}><div><strong>{Math.round(ratio * 100)}<small>%</small></strong><span>مسارات نشطة</span></div></div><div className="chart-legend"><span><i style={{ background: '#34a853' }}/>نشط <b>{active}</b></span><span><i style={{ background: '#e7ede9' }}/>مسودة <b>{total - active}</b></span></div></div>{!total && <p className="empty">أضف أول مسار لبدء متابعة الشبكة.</p>}</section><section className="chart-panel"><div className="chart-heading"><div><h2>مدة المسارات التقديرية</h2><p>أطول ٦ مسارات حسب وقت الرحلة بالدقائق</p></div><Clock size={20}/></div><div className="bar-chart duration-chart" role="img" aria-label={durations.map(r => `${r.name}: ${r.minutes} دقيقة`).join('، ')}>{durations.map(r => <div className="bar-row" key={r.id}><span title={r.name}>{r.name}<small>{r.code}</small></span><div className="bar-track"><div className="bar-fill" style={{ width: `${r.minutes / maxTime * 100}%`, background: r.color }}/></div><strong>{r.minutes}</strong></div>)}</div>{!durations.length && <p className="empty">لا توجد مسارات لعرض مددها بعد.</p>}<div className="chart-caption">تقديرات تعتمد على النقاط والسرعة والتوقفات، وليست بيانات مرور مباشرة.</div></section><section className="chart-panel network-overview"><div className="chart-heading"><div><h2>تفاصيل الشبكة</h2><p>مؤشرات محسوبة من بياناتك الحالية</p></div><Layers size={20}/></div><div className="overview-metric"><span>إجمالي أطوال المسارات</span><strong>{data.routes.reduce((s, r) => s + km(r.nodes), 0).toFixed(1)} <small>كم</small></strong></div><div className="overview-metric"><span>متوسط النقاط لكل مسار</span><strong>{total ? (data.routes.reduce((s, r) => s + r.nodes.length, 0) / total).toFixed(1) : 0} <small>نقطة</small></strong></div><div className="overview-metric"><span>مسارات تحتاج إضافة نقاط</span><strong>{data.routes.filter(r => r.nodes.length < 2).length} <small>مسار</small></strong></div><button className="button primary" onClick={onRoutes}>استعراض المسارات<ChevronLeft size={16}/></button></section></div><div className="dashboard-note"><span className="live-dot"/>تعكس الإحصائيات البيانات الحالية، بما فيها التعديلات التي لم تُحفظ بعد.</div></>;
}
