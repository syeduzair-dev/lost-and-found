import { useEffect, useState } from 'react';
import { collection, getCountFromServer, query, where, orderBy, limit, getDocs } from 'firebase/firestore';
import { db } from '../firebase';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie, Cell, Legend } from 'recharts';
import { formatDistanceToNow } from 'date-fns';

const COLORS = ['#2563EB', '#10B981', '#F59E0B', '#EF4444'];

export default function DashboardPage() {
  const [stats, setStats] = useState({ users: 0, items: 0, claims: 0, resolved: 0 });
  const [recentItems, setRecentItems] = useState([]);
  const [categoryData, setCategoryData] = useState([]);
  const [statusData, setStatusData] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadStats();
  }, []);

  async function loadStats() {
    try {
      const [users, items, claims, resolved] = await Promise.all([
        getCountFromServer(collection(db, 'users')),
        getCountFromServer(collection(db, 'items')),
        getCountFromServer(collection(db, 'claims')),
        getCountFromServer(query(collection(db, 'items'), where('status', '==', 'resolved'))),
      ]);

      setStats({
        users: users.data().count,
        items: items.data().count,
        claims: claims.data().count,
        resolved: resolved.data().count,
      });

      // Recent items
      const recentSnap = await getDocs(query(collection(db, 'items'), orderBy('createdAt', 'desc'), limit(5)));
      setRecentItems(recentSnap.docs.map(d => ({ id: d.id, ...d.data() })));

      // Category breakdown
      const cats = ['books', 'electronics', 'bags', 'idCards', 'keys', 'phones', 'other'];
      const catCounts = await Promise.all(
        cats.map(cat => getCountFromServer(query(collection(db, 'items'), where('category', '==', cat))))
      );
      setCategoryData(cats.map((cat, i) => ({
        name: cat.charAt(0).toUpperCase() + cat.slice(1),
        count: catCounts[i].data().count,
      })).filter(c => c.count > 0));

      // Status breakdown
      const statuses = ['lost', 'found', 'claimed', 'resolved'];
      const statusCounts = await Promise.all(
        statuses.map(s => getCountFromServer(query(collection(db, 'items'), where('status', '==', s))))
      );
      setStatusData(statuses.map((s, i) => ({
        name: s.charAt(0).toUpperCase() + s.slice(1),
        value: statusCounts[i].data().count,
      })).filter(s => s.value > 0));

    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  }

  if (loading) {
    return (
      <div className="space-y-6">
        <div className="h-8 w-48 bg-slate-200 rounded-lg animate-pulse" />
        <div className="grid grid-cols-4 gap-4">
          {[...Array(4)].map((_, i) => (
            <div key={i} className="h-28 bg-slate-200 rounded-2xl animate-pulse" />
          ))}
        </div>
      </div>
    );
  }

  const statCards = [
    { label: 'Total Users', value: stats.users, emoji: '👥', color: 'bg-blue-50', text: 'text-blue-600' },
    { label: 'Total Items', value: stats.items, emoji: '📦', color: 'bg-orange-50', text: 'text-orange-500' },
    { label: 'Total Claims', value: stats.claims, emoji: '✋', color: 'bg-purple-50', text: 'text-purple-600' },
    { label: 'Resolved', value: stats.resolved, emoji: '✅', color: 'bg-green-50', text: 'text-green-600' },
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-2xl font-bold text-slate-800">Dashboard</h1>
        <p className="text-sm text-slate-400 mt-1">Overview of your Lost & Found Campus platform</p>
      </div>

      {/* Stat cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {statCards.map(card => (
          <div key={card.label} className="bg-white rounded-2xl p-5 border border-slate-200 shadow-sm">
            <div className={`w-11 h-11 ${card.color} rounded-xl flex items-center justify-center text-xl mb-3`}>
              {card.emoji}
            </div>
            <div className={`text-3xl font-bold ${card.text}`}>{card.value}</div>
            <div className="text-sm text-slate-500 mt-1">{card.label}</div>
          </div>
        ))}
      </div>

      {/* Charts row */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Category bar chart */}
        <div className="bg-white rounded-2xl p-5 border border-slate-200">
          <h3 className="text-sm font-semibold text-slate-700 mb-4">Items by Category</h3>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={categoryData} margin={{ top: 0, right: 8, left: -20, bottom: 0 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
              <XAxis dataKey="name" tick={{ fontSize: 11 }} />
              <YAxis tick={{ fontSize: 11 }} />
              <Tooltip />
              <Bar dataKey="count" fill="#2563EB" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>

        {/* Status pie chart */}
        <div className="bg-white rounded-2xl p-5 border border-slate-200">
          <h3 className="text-sm font-semibold text-slate-700 mb-4">Items by Status</h3>
          <ResponsiveContainer width="100%" height={200}>
            <PieChart>
              <Pie data={statusData} cx="50%" cy="50%" outerRadius={75} dataKey="value" label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`} labelLine={false}>
                {statusData.map((_, i) => <Cell key={i} fill={COLORS[i % COLORS.length]} />)}
              </Pie>
              <Tooltip />
            </PieChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Recent Items */}
      <div className="bg-white rounded-2xl border border-slate-200">
        <div className="flex items-center justify-between px-5 py-4 border-b border-slate-100">
          <h3 className="text-sm font-semibold text-slate-700">Recent Posts</h3>
          <span className="text-xs text-blue-600 cursor-pointer hover:underline" onClick={() => window.location.href='/items'}>View all →</span>
        </div>
        <div className="divide-y divide-slate-100">
          {recentItems.length === 0 && (
            <div className="py-10 text-center text-slate-400 text-sm">No items yet</div>
          )}
          {recentItems.map(item => (
            <div key={item.id} className="flex items-center gap-3 px-5 py-3 hover:bg-slate-50">
              <span className="text-2xl w-8">{getCategoryEmoji(item.category)}</span>
              <div className="flex-1 min-w-0">
                <div className="text-sm font-semibold text-slate-700 truncate">{item.title}</div>
                <div className="text-xs text-slate-400">{item.location}</div>
              </div>
              <StatusBadge status={item.status} />
              <span className="text-xs text-slate-400 whitespace-nowrap">
                {item.createdAt?.toDate ? formatDistanceToNow(item.createdAt.toDate(), { addSuffix: true }) : '—'}
              </span>
            </div>
          ))}
        </div>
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

function getCategoryEmoji(cat) {
  const map = { books: '📚', electronics: '💻', bags: '🎒', idCards: '🪪', keys: '🔑', phones: '📱', other: '📦' };
  return map[cat] ?? '📦';
}
