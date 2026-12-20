import './globals.css';
export const metadata = { title: 'مكروو | إدارة المسارات', description: 'إدارة شبكة النقل والمدن والمسارات ونقاط الخريطة' };
export default function Layout({ children }: {
    children: React.ReactNode;
}) { return <html lang="ar" dir="rtl"><head><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Alexandria:wght@300;400;500;600;700&display=swap"/></head><body>{children}</body></html>; }
