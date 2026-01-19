'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import {
  LayoutDashboard,
  Users,
  Calendar,
  FileCheck,
  CreditCard,
  Settings,
  Store
} from 'lucide-react'

const menuItems = [
  { href: '/', icon: LayoutDashboard, label: 'لوحة التحكم' },
  { href: '/users', icon: Users, label: 'المستخدمين' },
  { href: '/events', icon: Calendar, label: 'الفعاليات' },
  { href: '/bookings', icon: Store, label: 'الحجوزات' },
  { href: '/kyb', icon: FileCheck, label: 'طلبات التوثيق' },
]

export function Sidebar() {
  const pathname = usePathname()

  return (
    <aside className="fixed right-0 top-0 h-screen w-64 bg-primary-500 text-white">
      <div className="p-6">
        <h1 className="text-xl font-bold">Maham Exhbo</h1>
        <p className="text-sm text-white/60">لوحة الإدارة</p>
      </div>

      <nav className="mt-6">
        {menuItems.map((item) => {
          const isActive = pathname === item.href
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`flex items-center gap-3 px-6 py-3 transition-colors ${
                isActive
                  ? 'bg-white/10 border-l-4 border-white'
                  : 'hover:bg-white/5'
              }`}
            >
              <item.icon size={20} />
              <span>{item.label}</span>
            </Link>
          )
        })}
      </nav>

      <div className="absolute bottom-0 left-0 right-0 p-6">
        <Link
          href="/settings"
          className="flex items-center gap-3 px-4 py-2 rounded-lg hover:bg-white/5 transition-colors"
        >
          <Settings size={20} />
          <span>الإعدادات</span>
        </Link>
      </div>
    </aside>
  )
}
