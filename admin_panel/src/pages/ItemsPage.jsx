import { useEffect, useState } from 'react';
import { collection, query, orderBy, onSnapshot, doc, updateDoc, deleteDoc, where } from 'firebase/firestore';
import { db } from '../firebase';
import { formatDistanceToNow } from 'date-fns';

const STATUS_FILTERS = ['all', 'lost', 'found', 'claimed', 'resolved'];

function getCategoryEmoji(cat) {
  const map = { books: '📚', electronics: '💻', bags: '🎒', idCards: '🪪', keys: '🔑', phones: '📱', other: '📦' };
  return map[cat] ?? '📦';
}

export default function ItemsPage() {
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [approvalFilter, setApprovalFilter] = useState('all'); // all | pending | approved
  const [actionLoading, setActionLoading] = useState(null);

  useEffect(() => {
    let q = query(collection(db, 'items'), orderBy('createdAt', 'desc'));
    const unsub = onSnapshot(q, snap => {
      setItems(snap.docs.map(d => ({ id: d.id, ...d.data() })));
      setLoading(false);
    });
    return unsub;
  }, []);

  const filtered = items.filter(item => {
    if (statusFilter !== 'all' && item.status !== statusFilter) return false;
    if (approvalFilter === 'pending' && item.isApproved !== false) return false;
    if (approvalFilter === 'approved' && item.isApproved === false) return false;
    if (search && !item.title?.toLowerCase().includes(search.toLowerCase()) &&
        !item.location?.toLowerCase().includes(search.toLowerCase())) return false;
    return true;
  });

  const toggleApproval = async (item) => {
    setActionLoading(item.id + '_approve');
    await updateDoc(doc(db, 'items', item.id), { isApproved: !item.isApproved });
    setActionLoading(null);
  };

  const deleteItem = async (id) => {
    if (!window.confirm('Delete this item permanently?')) return;
    setActionLoading(id + '_delete');
    await deleteDoc(doc(db, 'items', id));
    setActionLoading(null);
  };

  const markResolved = async (id) => {
    setActionLoading(id + '_resolve');
    await updateDoc(doc(db, 'items', id), { status: 'resolved' });
    setActionLoading(null);
  };

  return (
    <div className="space-y-5">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-800">Items</h1>
          <p className="text-sm text-slate-400">{filtered.length} items shown</p>
        </div>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-2xl border border-slate-200 p-4 flex flex-wrap gap-3 items-center">
        <input
          value={search}
          onChange={e => setSearch(e.target.value)}
          placeholder="Search items..."
          className="flex-1 min-w-48 px-3 py-2 text-sm border border-slate-200 rounded-xl focus:outline-none focus:border-blue-500"
        />
        <div className="flex gap-2 flex-wrap">
          {STATUS_FILTERS.map(s => (
            <button
              key={s}
              onClick={() => setStatusFilter(s)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors ${
                statusFilter === s ? 'bg-blue-600 text-white' : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
              }`}
            >
              {s.charAt(0).toUpperCase() + s.slice(1)}
            </button>
          ))}
        </div>
        <select
          value={approvalFilter}
          onChange={e => setApprovalFilter(e.target.value)}
          className="px-3 py-2 text-sm border border-slate-200 rounded-xl focus:outline-none"
        >
          <option value="all">All Approval</option>
          <option value="pending">Pending Approval</option>
          <option value="approved">Approved</option>
        </select>
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden">
        {loading ? (
          <div className="py-16 text-center text-slate-400">Loading items...</div>
        ) : filtered.length === 0 ? (
          <div className="py-16 text-center">
            <div className="text-4xl mb-3">📦</div>
            <p className="text-slate-500">No items found</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-slate-50 border-b border-slate-200">
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Item</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Category</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Status</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Posted By</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Date</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Approved</th>
                  <th className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filtered.map(item => (
                  <tr key={item.id} className="hover:bg-slate-50 transition-colors">
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        {item.imageUrls?.[0] ? (
                          <img src={item.imageUrls[0]} alt="" className="w-10 h-10 rounded-lg object-cover flex-shrink-0" />
                        ) : (
                          <div className="w-10 h-10 rounded-lg bg-slate-100 flex items-center justify-center text-lg flex-shrink-0">
                            {getCategoryEmoji(item.category)}
                          </div>
                        )}
                        <div>
                          <div className="font-semibold text-slate-800 line-clamp-1">{item.title}</div>
                          <div className="text-xs text-slate-400 line-clamp-1">{item.location}</div>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-slate-600">{getCategoryEmoji(item.category)} {item.category}</td>
                    <td className="px-4 py-3"><StatusBadge status={item.status} /></td>
                    <td className="px-4 py-3 text-slate-600 text-xs">{item.postedByName}</td>
                    <td className="px-4 py-3 text-slate-400 text-xs whitespace-nowrap">
                      {item.createdAt?.toDate ? formatDistanceToNow(item.createdAt.toDate(), { addSuffix: true }) : '—'}
                    </td>
                    <td className="px-4 py-3">
                      <span className={`px-2 py-1 rounded-full text-xs font-semibold ${item.isApproved !== false ? 'bg-green-50 text-green-600' : 'bg-orange-50 text-orange-500'}`}>
                        {item.isApproved !== false ? 'Approved' : 'Pending'}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1">
                        <ActionBtn
                          label={item.isApproved !== false ? 'Unapprove' : 'Approve'}
                          color={item.isApproved !== false ? 'orange' : 'green'}
                          loading={actionLoading === item.id + '_approve'}
                          onClick={() => toggleApproval(item)}
                        />
                        {item.status !== 'resolved' && (
                          <ActionBtn
                            label="Resolve"
                            color="blue"
                            loading={actionLoading === item.id + '_resolve'}
                            onClick={() => markResolved(item.id)}
                          />
                        )}
                        <ActionBtn
                          label="Delete"
                          color="red"
                          loading={actionLoading === item.id + '_delete'}
                          onClick={() => deleteItem(item.id)}
                        />
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

function StatusBadge({ status }) {
  const map = {
    lost: 'bg-red-50 text-red-600',
    found: 'bg-green-50 text-green-600',
    claimed: 'bg-orange-50 text-orange-500',
    resolved: 'bg-blue-50 text-blue-600',
  };
  return (
    <span className={`px-2.5 py-1 rounded-full text-xs font-semibold ${map[status] ?? 'bg-slate-100 text-slate-500'}`}>
      {status?.charAt(0).toUpperCase() + status?.slice(1)}
    </span>
  );
}

function ActionBtn({ label, color, onClick, loading }) {
  const colors = {
    green: 'bg-green-50 text-green-700 hover:bg-green-100',
    red: 'bg-red-50 text-red-600 hover:bg-red-100',
    blue: 'bg-blue-50 text-blue-600 hover:bg-blue-100',
    orange: 'bg-orange-50 text-orange-600 hover:bg-orange-100',
  };
  return (
    <button
      onClick={onClick}
      disabled={loading}
      className={`px-2.5 py-1 rounded-lg text-xs font-medium transition-colors ${colors[color]} disabled:opacity-50`}
    >
      {loading ? '...' : label}
    </button>
  );
}
