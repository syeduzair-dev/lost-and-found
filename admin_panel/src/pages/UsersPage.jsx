import { useEffect, useState } from 'react';
import {
  collection, query, orderBy, onSnapshot,
  doc, updateDoc, deleteDoc,
} from 'firebase/firestore';
import { db } from '../firebase';
import { formatDistanceToNow } from 'date-fns';

export default function UsersPage() {
  const [users, setUsers]           = useState([]);
  const [loading, setLoading]       = useState(true);
  const [search, setSearch]         = useState('');
  const [roleFilter, setRoleFilter] = useState('all'); // all | admin | student
  const [actionLoading, setAction]  = useState(null);
  const [selected, setSelected]     = useState(null); // detail modal

  useEffect(() => {
    const unsub = onSnapshot(
      query(collection(db, 'users'), orderBy('createdAt', 'desc')),
      (snap) => {
        setUsers(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
        setLoading(false);
      },
    );
    return unsub;
  }, []);

  const filtered = users.filter((u) => {
    if (roleFilter === 'admin' && !u.isAdmin) return false;
    if (roleFilter === 'student' && u.isAdmin) return false;
    if (search) {
      const q = search.toLowerCase();
      return (
        u.name?.toLowerCase().includes(q) ||
        u.email?.toLowerCase().includes(q) ||
        u.studentId?.toLowerCase().includes(q) ||
        u.department?.toLowerCase().includes(q)
      );
    }
    return true;
  });

  const toggleAdmin = async (user) => {
    const key = user.id + '_admin';
    setAction(key);
    await updateDoc(doc(db, 'users', user.id), { isAdmin: !user.isAdmin });
    setAction(null);
  };

  const deleteUser = async (id) => {
    if (!window.confirm('Delete this user account? Their posts will remain.')) return;
    const key = id + '_del';
    setAction(key);
    await deleteDoc(doc(db, 'users', id));
    setAction(null);
    if (selected?.id === id) setSelected(null);
  };

  const stats = {
    total: users.length,
    admins: users.filter((u) => u.isAdmin).length,
    active: users.filter((u) => (u.postsCount ?? 0) > 0).length,
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex items-center justify-between flex-wrap gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-800">Users</h1>
          <p className="text-sm text-slate-400">{filtered.length} of {stats.total} users shown</p>
        </div>
        <div className="flex gap-3">
          <StatPill label="Total" value={stats.total} color="blue" />
          <StatPill label="Admins" value={stats.admins} color="purple" />
          <StatPill label="Active Posters" value={stats.active} color="green" />
        </div>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-2xl border border-slate-200 p-4 flex flex-wrap gap-3 items-center">
        <div className="relative flex-1 min-w-52">
          <span className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400 text-sm">🔍</span>
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search by name, email, student ID..."
            className="w-full pl-9 pr-3 py-2 text-sm border border-slate-200 rounded-xl focus:outline-none focus:border-blue-500"
          />
          {search && (
            <button
              onClick={() => setSearch('')}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 text-xs"
            >✕</button>
          )}
        </div>
        <div className="flex gap-2">
          {['all', 'student', 'admin'].map((r) => (
            <button
              key={r}
              onClick={() => setRoleFilter(r)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors ${
                roleFilter === r
                  ? 'bg-blue-600 text-white'
                  : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
              }`}
            >
              {r.charAt(0).toUpperCase() + r.slice(1)}
            </button>
          ))}
        </div>
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden">
        {loading ? (
          <LoadingRows cols={7} />
        ) : filtered.length === 0 ? (
          <EmptyState emoji="👥" message="No users found" />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-slate-50 border-b border-slate-100">
                  {['User', 'Student ID', 'Department', 'Posts / Claims', 'Joined', 'Role', 'Actions'].map((h) => (
                    <th key={h} className="text-left px-4 py-3 text-xs font-semibold text-slate-500 uppercase tracking-wide whitespace-nowrap">
                      {h}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filtered.map((user) => (
                  <tr key={user.id} className="hover:bg-slate-50 transition-colors">
                    {/* User */}
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2.5">
                        <Avatar name={user.name} photoUrl={user.photoUrl} size="sm" />
                        <div className="min-w-0">
                          <div
                            className="font-semibold text-slate-800 truncate max-w-[140px] cursor-pointer hover:text-blue-600"
                            onClick={() => setSelected(user)}
                          >
                            {user.name}
                          </div>
                          <div className="text-xs text-slate-400 truncate max-w-[140px]">{user.email}</div>
                        </div>
                      </div>
                    </td>
                    {/* Student ID */}
                    <td className="px-4 py-3 text-xs text-slate-500">{user.studentId ?? '—'}</td>
                    {/* Dept */}
                    <td className="px-4 py-3 text-xs text-slate-500 max-w-[100px] truncate">{user.department ?? '—'}</td>
                    {/* Counts */}
                    <td className="px-4 py-3">
                      <div className="flex gap-1.5">
                        <span className="bg-blue-50 text-blue-600 text-xs font-semibold px-2 py-0.5 rounded-lg">
                          {user.postsCount ?? 0} posts
                        </span>
                        <span className="bg-purple-50 text-purple-600 text-xs font-semibold px-2 py-0.5 rounded-lg">
                          {user.claimsCount ?? 0} claims
                        </span>
                      </div>
                    </td>
                    {/* Date */}
                    <td className="px-4 py-3 text-xs text-slate-400 whitespace-nowrap">
                      {user.createdAt?.toDate
                        ? formatDistanceToNow(user.createdAt.toDate(), { addSuffix: true })
                        : '—'}
                    </td>
                    {/* Role */}
                    <td className="px-4 py-3">
                      <span className={`px-2.5 py-1 rounded-full text-xs font-semibold ${
                        user.isAdmin
                          ? 'bg-purple-50 text-purple-600'
                          : 'bg-slate-100 text-slate-500'
                      }`}>
                        {user.isAdmin ? '🛡 Admin' : 'Student'}
                      </span>
                    </td>
                    {/* Actions */}
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1">
                        <ActionBtn
                          label={user.isAdmin ? 'Revoke Admin' : 'Make Admin'}
                          color={user.isAdmin ? 'orange' : 'purple'}
                          loading={actionLoading === user.id + '_admin'}
                          onClick={() => toggleAdmin(user)}
                        />
                        <ActionBtn
                          label="Delete"
                          color="red"
                          loading={actionLoading === user.id + '_del'}
                          onClick={() => deleteUser(user.id)}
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

      {/* User Detail Modal */}
      {selected && (
        <UserModal user={selected} onClose={() => setSelected(null)} />
      )}
    </div>
  );
}

function UserModal({ user, onClose }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40">
      <div className="bg-white rounded-2xl shadow-2xl w-full max-w-sm p-6 relative">
        <button onClick={onClose} className="absolute top-4 right-4 text-slate-400 hover:text-slate-600 text-lg">✕</button>
        <div className="text-center mb-5">
          <Avatar name={user.name} photoUrl={user.photoUrl} size="lg" className="mx-auto mb-3" />
          <div className="text-lg font-bold text-slate-800">{user.name}</div>
          <div className="text-sm text-slate-400">{user.email}</div>
          {user.isAdmin && (
            <span className="inline-block mt-1 bg-purple-50 text-purple-600 text-xs font-semibold px-3 py-0.5 rounded-full">Admin</span>
          )}
        </div>
        <div className="space-y-2 text-sm">
          {[
            ['Student ID', user.studentId],
            ['Department', user.department],
            ['Phone', user.phone],
            ['Posts', user.postsCount ?? 0],
            ['Claims', user.claimsCount ?? 0],
            ['Resolved', user.resolvedCount ?? 0],
          ].map(([label, value]) => value != null && (
            <div key={label} className="flex justify-between py-1.5 border-b border-slate-100">
              <span className="text-slate-500">{label}</span>
              <span className="font-semibold text-slate-700">{value || '—'}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

/* ─── Shared sub-components ─────────────────────────────────── */
function Avatar({ name, photoUrl, size = 'sm', className = '' }) {
  const sz = size === 'lg' ? 'w-16 h-16 text-xl rounded-2xl' : 'w-9 h-9 text-sm rounded-xl';
  if (photoUrl) {
    return <img src={photoUrl} alt={name} className={`${sz} object-cover flex-shrink-0 ${className}`} />;
  }
  return (
    <div className={`${sz} bg-blue-600 flex items-center justify-center text-white font-bold flex-shrink-0 ${className}`}>
      {name?.[0]?.toUpperCase() ?? 'U'}
    </div>
  );
}

function StatPill({ label, value, color }) {
  const colors = {
    blue: 'bg-blue-50 text-blue-600',
    purple: 'bg-purple-50 text-purple-600',
    green: 'bg-green-50 text-green-600',
  };
  return (
    <div className={`px-3 py-1.5 rounded-xl text-xs font-semibold ${colors[color]}`}>
      {value} {label}
    </div>
  );
}

function ActionBtn({ label, color, onClick, loading }) {
  const colors = {
    green: 'bg-green-50 text-green-700 hover:bg-green-100',
    red: 'bg-red-50 text-red-600 hover:bg-red-100',
    blue: 'bg-blue-50 text-blue-600 hover:bg-blue-100',
    orange: 'bg-orange-50 text-orange-600 hover:bg-orange-100',
    purple: 'bg-purple-50 text-purple-600 hover:bg-purple-100',
  };
  return (
    <button
      onClick={onClick}
      disabled={loading}
      className={`px-2.5 py-1 rounded-lg text-xs font-medium transition-colors whitespace-nowrap ${colors[color]} disabled:opacity-50`}
    >
      {loading ? '…' : label}
    </button>
  );
}

function LoadingRows({ cols }) {
  return (
    <div className="p-6 space-y-3">
      {[...Array(5)].map((_, i) => (
        <div key={i} className="h-12 bg-slate-100 rounded-xl animate-pulse" />
      ))}
    </div>
  );
}

function EmptyState({ emoji, message }) {
  return (
    <div className="py-16 text-center">
      <div className="text-4xl mb-3">{emoji}</div>
      <p className="text-slate-500 text-sm">{message}</p>
    </div>
  );
}
