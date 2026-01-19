'use client'

import { Plus, Edit, Trash2, Eye } from 'lucide-react'

const events = [
  { id: '1', name: 'بوليفارد وورلد', startDate: '2024-10-15', endDate: '2025-03-31', status: 'active', listings: 45 },
  { id: '2', name: 'بوليفارد سيتي', startDate: '2024-11-01', endDate: '2025-02-28', status: 'active', listings: 38 },
  { id: '3', name: 'على خطاه', startDate: '2024-09-01', endDate: '2025-06-30', status: 'active', listings: 22 },
]

export default function EventsPage() {
  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h1 className="text-2xl font-bold text-gray-900">الفعاليات</h1>
        <button className="btn-primary flex items-center gap-2">
          <Plus size={18} />
          إضافة فعالية
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {events.map((event) => (
          <div key={event.id} className="card">
            <div className="h-32 bg-gradient-to-br from-primary-500 to-primary-600 rounded-lg mb-4 flex items-center justify-center">
              <span className="text-white text-4xl">🎪</span>
            </div>

            <h3 className="text-lg font-semibold text-gray-900 mb-2">{event.name}</h3>

            <div className="space-y-2 text-sm text-gray-500 mb-4">
              <p>📅 {event.startDate} - {event.endDate}</p>
              <p>🏪 {event.listings} موقع</p>
            </div>

            <div className="flex items-center justify-between">
              <span className={`px-3 py-1 rounded-full text-xs ${
                event.status === 'active' ? 'bg-green-100 text-green-700' : 'bg-gray-100 text-gray-700'
              }`}>
                {event.status === 'active' ? 'نشطة' : 'منتهية'}
              </span>

              <div className="flex items-center gap-1">
                <button className="p-2 hover:bg-gray-100 rounded-lg">
                  <Eye size={16} className="text-gray-500" />
                </button>
                <button className="p-2 hover:bg-gray-100 rounded-lg">
                  <Edit size={16} className="text-gray-500" />
                </button>
                <button className="p-2 hover:bg-red-100 rounded-lg">
                  <Trash2 size={16} className="text-red-500" />
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}
