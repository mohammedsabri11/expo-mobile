'use client'

import { useState } from 'react'
import { FileCheck, FileX, Eye, Download } from 'lucide-react'

const kybRequests = [
  { id: '1', user: 'أحمد محمد', email: 'ahmed@example.com', docType: 'السجل التجاري', date: '2024-01-15', status: 'pending' },
  { id: '2', user: 'محمد علي', email: 'mohammed@example.com', docType: 'شهادة ضريبة', date: '2024-01-14', status: 'pending' },
  { id: '3', user: 'خالد سعود', email: 'khalid@example.com', docType: 'السجل التجاري', date: '2024-01-13', status: 'approved' },
]

const docTypeLabels: Record<string, string> = {
  commercial_register: 'السجل التجاري',
  vat_certificate: 'شهادة ضريبة',
  national_id: 'الهوية الوطنية',
}

export default function KybPage() {
  const [selectedRequest, setSelectedRequest] = useState<string | null>(null)

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h1 className="text-2xl font-bold text-gray-900">طلبات التوثيق (KYB)</h1>
        <div className="flex items-center gap-2">
          <span className="px-3 py-1 bg-yellow-100 text-yellow-700 rounded-full text-sm">
            {kybRequests.filter(r => r.status === 'pending').length} طلب قيد المراجعة
          </span>
        </div>
      </div>

      <div className="card">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-gray-100">
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">المستثمر</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">نوع المستند</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">تاريخ الطلب</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">الحالة</th>
                <th className="text-right py-3 px-4 text-sm font-medium text-gray-500">إجراءات</th>
              </tr>
            </thead>
            <tbody>
              {kybRequests.map((request) => (
                <tr key={request.id} className="border-b border-gray-50 hover:bg-gray-50">
                  <td className="py-3 px-4">
                    <div>
                      <p className="text-sm font-medium text-gray-900">{request.user}</p>
                      <p className="text-xs text-gray-500">{request.email}</p>
                    </div>
                  </td>
                  <td className="py-3 px-4 text-sm text-gray-900">{request.docType}</td>
                  <td className="py-3 px-4 text-sm text-gray-500">{request.date}</td>
                  <td className="py-3 px-4">
                    <span className={`px-3 py-1 rounded-full text-xs ${
                      request.status === 'pending' ? 'bg-yellow-100 text-yellow-700' :
                      request.status === 'approved' ? 'bg-green-100 text-green-700' :
                      'bg-red-100 text-red-700'
                    }`}>
                      {request.status === 'pending' ? 'قيد المراجعة' :
                       request.status === 'approved' ? 'مقبول' : 'مرفوض'}
                    </span>
                  </td>
                  <td className="py-3 px-4">
                    <div className="flex items-center gap-2">
                      <button className="p-2 hover:bg-gray-100 rounded-lg" title="عرض المستند">
                        <Eye size={18} className="text-gray-500" />
                      </button>
                      {request.status === 'pending' && (
                        <>
                          <button className="p-2 hover:bg-green-100 rounded-lg" title="قبول">
                            <FileCheck size={18} className="text-green-500" />
                          </button>
                          <button className="p-2 hover:bg-red-100 rounded-lg" title="رفض">
                            <FileX size={18} className="text-red-500" />
                          </button>
                        </>
                      )}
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
