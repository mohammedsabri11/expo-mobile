'use client'

import { Users, Calendar, CreditCard, Store, TrendingUp, TrendingDown } from 'lucide-react'

const stats = [
  { label: 'إجمالي المستخدمين', value: '2,453', change: '+12%', up: true, icon: Users, color: 'bg-blue-500' },
  { label: 'الفعاليات النشطة', value: '12', change: '+3', up: true, icon: Calendar, color: 'bg-green-500' },
  { label: 'الحجوزات هذا الشهر', value: '156', change: '+28%', up: true, icon: Store, color: 'bg-purple-500' },
  { label: 'الإيرادات', value: '1.2M', change: '+15%', up: true, icon: CreditCard, color: 'bg-orange-500' },
]

const recentBookings = [
  { id: '1', tenant: 'سارة أحمد', listing: 'F-101', event: 'بوليفارد وورلد', status: 'pending', price: 50000 },
  { id: '2', tenant: 'محمد علي', listing: 'R-201', event: 'بوليفارد سيتي', status: 'approved', price: 60000 },
  { id: '3', tenant: 'فاطمة خالد', listing: 'A-301', event: 'على خطاه', status: 'paid', price: 35000 },
]

const statusColors: Record<string, string> = {
  pending: 'bg-yellow-100 text-yellow-700',
  approved: 'bg-blue-100 text-blue-700',
  paid: 'bg-green-100 text-green-700',
  rejected: 'bg-red-100 text-red-700',
}

const statusLabels: Record<string, string> = {
  pending: 'قيد المراجعة',
  approved: 'تمت الموافقة',
  paid: 'مدفوع',
  rejected: 'مرفوض',
}

export default function DashboardPage() {
  return (
    <div>
      <h1 className="text-2xl font-bold text-gray-900 mb-6">لوحة التحكم</h1>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        {stats.map((stat) => (
          <div key={stat.label} className="card">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-gray-500">{stat.label}</p>
                <p className="text-2xl font-bold text-gray-900 mt-1">{stat.value}</p>
                <div className="flex items-center gap-1 mt-2">
                  {stat.up ? (
                    <TrendingUp size={14} className="text-green-500" />
                  ) : (
                    <TrendingDown size={14} className="text-red-500" />
                  )}
                  <span className={`text-sm ${stat.up ? 'text-green-500' : 'text-red-500'}`}>
                    {stat.change}
                  </span>
                </div>
              </div>
              <div className={`w-12 h-12 ${stat.color} rounded-lg flex items-center justify-center`}>
                <stat.icon size={24} className="text-white" />
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Recent Bookings */}
      <div className="card">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-semibold text-gray-900">آخر الحجوزات</h2>
          <button className="text-primary-500 text-sm hover:underline">عرض الكل</button>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-gray-100">
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">المستأجر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الموقع</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الفعالية</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">السعر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الحالة</th>
              </tr>
            </thead>
            <tbody>
              {recentBookings.map((booking) => (
                <tr key={booking.id} className="border-b border-gray-50 hover:bg-gray-50">
                  <td className="py-3 px-4 text-sm text-gray-900">{booking.tenant}</td>
                  <td className="py-3 px-4 text-sm text-gray-900">{booking.listing}</td>
                  <td className="py-3 px-4 text-sm text-gray-500">{booking.event}</td>
                  <td className="py-3 px-4 text-sm font-medium text-gray-900">
                    {booking.price.toLocaleString()} ريال
                  </td>
                  <td className="py-3 px-4">
                    <span className={`px-3 py-1 rounded-full text-xs ${statusColors[booking.status]}`}>
                      {statusLabels[booking.status]}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  )
}
