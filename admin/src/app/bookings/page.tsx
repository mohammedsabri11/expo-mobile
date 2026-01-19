'use client'

import { useState } from 'react'
import { Search, Filter, Eye, Check, X } from 'lucide-react'

const bookings = [
  { id: '1', tenant: 'سارة أحمد', investor: 'أحمد محمد', listing: 'F-101', event: 'بوليفارد وورلد', price: 50000, status: 'pending', date: '2024-01-15' },
  { id: '2', tenant: 'محمد علي', investor: 'خالد سعود', listing: 'R-201', event: 'بوليفارد سيتي', price: 60000, status: 'approved', date: '2024-01-14' },
  { id: '3', tenant: 'فاطمة خالد', investor: 'أحمد محمد', listing: 'A-301', event: 'على خطاه', price: 35000, status: 'paid', date: '2024-01-13' },
  { id: '4', tenant: 'نورة سعد', investor: 'خالد سعود', listing: 'F-102', event: 'بوليفارد وورلد', price: 40000, status: 'rejected', date: '2024-01-12' },
]

const statusColors: Record<string, string> = {
  pending: 'bg-yellow-100 text-yellow-700',
  approved: 'bg-blue-100 text-blue-700',
  paid: 'bg-green-100 text-green-700',
  rejected: 'bg-red-100 text-red-700',
  completed: 'bg-gray-100 text-gray-700',
}

const statusLabels: Record<string, string> = {
  pending: 'قيد المراجعة',
  approved: 'تمت الموافقة',
  paid: 'مدفوع',
  rejected: 'مرفوض',
  completed: 'مكتمل',
}

export default function BookingsPage() {
  const [filter, setFilter] = useState('all')

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h1 className="text-2xl font-bold text-gray-900">الحجوزات</h1>
        <div className="flex items-center gap-2">
          <span className="px-3 py-1 bg-yellow-100 text-yellow-700 rounded-full text-sm">
            {bookings.filter(b => b.status === 'pending').length} قيد المراجعة
          </span>
        </div>
      </div>

      {/* Filters */}
      <div className="card mb-6">
        <div className="flex items-center gap-4">
          <div className="relative flex-1 max-w-md">
            <Search className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400" size={20} />
            <input type="text" placeholder="بحث..." className="input pr-10" />
          </div>

          <select value={filter} onChange={(e) => setFilter(e.target.value)} className="input w-40">
            <option value="all">كل الحالات</option>
            <option value="pending">قيد المراجعة</option>
            <option value="approved">تمت الموافقة</option>
            <option value="paid">مدفوع</option>
            <option value="rejected">مرفوض</option>
          </select>
        </div>
      </div>

      {/* Bookings Table */}
      <div className="card">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-gray-100">
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">المستأجر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">المستثمر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الموقع</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الفعالية</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">السعر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">التاريخ</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الحالة</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">إجراءات</th>
              </tr>
            </thead>
            <tbody>
              {bookings.map((booking) => (
                <tr key={booking.id} className="border-b border-gray-50 hover:bg-gray-50">
                  <td className="py-3 px-4 text-sm text-gray-900">{booking.tenant}</td>
                  <td className="py-3 px-4 text-sm text-gray-500">{booking.investor}</td>
                  <td className="py-3 px-4 text-sm font-medium text-gray-900">{booking.listing}</td>
                  <td className="py-3 px-4 text-sm text-gray-500">{booking.event}</td>
                  <td className="py-3 px-4 text-sm font-medium text-gray-900">
                    {booking.price.toLocaleString()} ريال
                  </td>
                  <td className="py-3 px-4 text-sm text-gray-500">{booking.date}</td>
                  <td className="py-3 px-4">
                    <span className={`px-3 py-1 rounded-full text-xs ${statusColors[booking.status]}`}>
                      {statusLabels[booking.status]}
                    </span>
                  </td>
                  <td className="py-3 px-4">
                    <div className="flex items-center gap-1">
                      <button className="p-2 hover:bg-gray-100 rounded-lg" title="عرض التفاصيل">
                        <Eye size={16} className="text-gray-500" />
                      </button>
                    </div>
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
