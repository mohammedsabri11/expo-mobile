'use client'

import { useState } from 'react'
import { Search, Filter, MoreVertical, UserCheck, UserX } from 'lucide-react'

const users = [
  { id: '1', name: 'أحمد محمد', email: 'ahmed@example.com', role: 'investor', status: true, verified: true },
  { id: '2', name: 'سارة أحمد', email: 'sara@example.com', role: 'tenant', status: true, verified: true },
  { id: '3', name: 'محمد علي', email: 'mohammed@example.com', role: 'investor', status: true, verified: false },
  { id: '4', name: 'فاطمة خالد', email: 'fatima@example.com', role: 'tenant', status: false, verified: true },
]

const roleLabels: Record<string, string> = {
  admin: 'مدير',
  investor: 'مستثمر',
  tenant: 'مستأجر',
}

export default function UsersPage() {
  const [filter, setFilter] = useState('all')

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h1 className="text-2xl font-bold text-gray-900">المستخدمين</h1>
        <button className="btn-primary">إضافة مستخدم</button>
      </div>

      {/* Filters */}
      <div className="card mb-6">
        <div className="flex items-center gap-4">
          <div className="relative flex-1 max-w-md">
            <Search className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400" size={20} />
            <input
              type="text"
              placeholder="بحث عن مستخدم..."
              className="input pr-10"
            />
          </div>

          <select
            value={filter}
            onChange={(e) => setFilter(e.target.value)}
            className="input w-40"
          >
            <option value="all">الكل</option>
            <option value="investor">مستثمرين</option>
            <option value="tenant">مستأجرين</option>
          </select>
        </div>
      </div>

      {/* Users Table */}
      <div className="card">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-gray-100">
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">المستخدم</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">البريد الإلكتروني</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">النوع</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">التوثيق</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الحالة</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">إجراءات</th>
              </tr>
            </thead>
            <tbody>
              {users.map((user) => (
                <tr key={user.id} className="border-b border-gray-50 hover:bg-gray-50">
                  <td className="py-3 px-4">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 bg-primary-500 rounded-full flex items-center justify-center text-white text-sm">
                        {user.name[0]}
                      </div>
                      <span className="text-sm text-gray-900">{user.name}</span>
                    </div>
                  </td>
                  <td className="py-3 px-4 text-sm text-gray-500">{user.email}</td>
                  <td className="py-3 px-4">
                    <span className="px-3 py-1 rounded-full text-xs bg-gray-100 text-gray-700">
                      {roleLabels[user.role]}
                    </span>
                  </td>
                  <td className="py-3 px-4">
                    {user.verified ? (
                      <UserCheck size={18} className="text-green-500" />
                    ) : (
                      <UserX size={18} className="text-gray-400" />
                    )}
                  </td>
                  <td className="py-3 px-4">
                    <span className={`px-3 py-1 rounded-full text-xs ${
                      user.status ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'
                    }`}>
                      {user.status ? 'نشط' : 'معطل'}
                    </span>
                  </td>
                  <td className="py-3 px-4">
                    <button className="p-2 hover:bg-gray-100 rounded-lg">
                      <MoreVertical size={18} className="text-gray-500" />
                    </button>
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
