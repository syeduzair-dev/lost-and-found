import { useEffect, useState } from 'react';
import {
  collection, query, where,
  getCountFromServer, getDocs, orderBy, limit,
} from 'firebase/firestore';
import { db } from '../firebase';
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer,
  PieChart, Pie, Cell, Legend,
  AreaChart, Area,
} from 'recharts';
import { format, subDays, startOfDay } from 'date-fns';

const BLUE_PALETTE = ['#2563EB', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#EC4899', '#06B6D4'];

export default function ReportsPage() {
  const [stats, setStats]           = useState(null);
  const [categoryData, setCatData]  = useState([]);
  const [statusData, setStatusData] = useState([]);
  const [trendData, setTrendData]   = useState([]);
  const [loading, setLoading]       = useState(true);

  useEffect(() => {
    loadAll();
  }, []);

  async function loadAll() {
    try {
      // ── Aggregate counts ──────────────────────────────────
      const [
        totalItems, lostItems, foundItems, resolvedItems, claimedItems,
        totalUsers, totalClaims, pendingClaims, approvedClaims,
      ] = await Promise.all([
        getCountFromServer(collection(db, 'items')),
        getCountFromServer(query(collection(db, 'items'), where('status', '==', 'lost'))),
        getCountFromServer(query(collection(db, 'items'), where('status', '==', 'found'))),
        getCountFromServer(query(collection(db, 'items'), where('status', '==', 'resolved'))),
        getCountFromServer(query(collection(db, 'items'), where('status', '==', 'claimed'))),
        getCountFromServer(collection(db, 'users')),
        getCountFromServer(collection(db, 'claims')),
        getCountFromServer(query(collection(db, 'claims'), where('status', '==', 'pending'))),
        getCountFromServer(query(collection(db, 'claims'), where('status', '==', 'approved'))),
      ]);

      const ti = totalItems.data().count;
      const ri = resolvedItems.data().count;

      setStats({
        totalItems: ti,
        lostItems: lostItems.data().count,
        foundItems: foundItems.data().count,
        resolvedItems: ri,
        claimedItems: claimedItems.data().count,
        totalUsers: totalUsers.data().count,
        totalClaims: totalClaims.data().count,
        pendingClaims: pendingClaims.data().count,
        approvedClaims: approvedClaims.data().count,
        resolutionRate: ti > 0 ? ((ri / ti) * 100).toFixed(1) : '0',
      });

      // ── Category breakdown ────────────────────────────────
      const cats = ['books', 'electronics', 'bags', 'idCards', 'keys', 'phones', 'other'];
      const catCounts = await Promise.all(
        cats.map((c) => getCountFromServer(query(collection(db, 'items'), where('category', '==', c)))),
      );
      setCatData(
        cats
          .map((c, i) => ({ name: c.charAt(0).toUpperCase() + c.slice(1), count: catCounts[i].data().count }))
          .filter((d) => d.count > 0)
          .sort((a, b) => b.count - a.count),
      );

      // ── Status breakdown ──────────────────────────────────
      setStatusData([
        { name: 'Lost',     value: lostItems.data().count },
        { name: 'Found',    value: foundItems.data().count },
        { name: 'Claimed',  value: claimedItems.data().count },
        { name: 'Resolved', value: ri },
      ].filter((d) => d.value > 0));

      // ── 7-day trend (posts per day) ───────────────────────
      const sevenDaysAgo = subDays(new Date(), 7);
      const recentSnap = await getDocs(
        query(collection(db, 'items'), orderBy('createdAt', 'desc'), limit(200)),
      );
      const byDay = {};
      for (let i = 6; i >= 0; i--) {
        const d = format(subDays(new Date(), i), 'MMM d');
        byDay[d] = 0;
      }
      recentSnap.docs.forEach((d) => {
        const createdAt = d.data().createdAt?.toDate();
        if (createdAt && createdAt >= sevenDaysAgo) {
          const key = format(createdAt, 'MMM d');
          if (key in byDay) byDay[key]++;
        }
      });
      setTrendData(Object.entries(byDay).map(([date, posts]) => ({ date, posts })));
    } catch (e) {
      console.error('Reports load error:', e);
    } finally {
      setLoading(false);
    }
  }

  if (loading) {
    return (
      <div className="space-y-5">
        <div className="h-8 w-48 bg-slate-200 rounded-lg animate-pulse" />
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          {[...Array(8)].map((_, i) => (
            <div key={i} className="h-28 bg-slate-200 rounded-2xl animate-pulse" />
          ))}
        </div>
      </div>
    );
  }

  const metricCards = [
    { label: 'Total Items',    value: stats.totalItems,    emoji: '📦', color: 'blue',   sub: 'All time posts' },
    { label: 'Lost Items',     value: stats.lostItems,     emoji: '😢', color: 'red',    sub: 'Currently active' },
    { label: 'Found Items',    value: stats.foundItems,    emoji: '🎉', color: 'green',  sub: 'Currently active' },
    { label: 'Resolved',       value: stats.resolvedItems, emoji: '✅', color: 'green',  sub: 'Successfully returned' },
    { label: 'Total Users',    value: stats.totalUsers,    emoji: '👥', color: 'blue',   sub: 'Registered students' },
    { label: 'Total Claims',   value: stats.totalClaims,   emoji: '✋', color: 'purple', sub: 'All time claims' },
    { label: 'Pending Claims', value: stats.pendingClaims, emoji: '⏳', color: 'orange', sub: 'Awaiting review' },
    { label: 'Resolution Rate',value: `${stats.resolutionRate}%`, emoji: '📊', color: 'blue', sub: 'Items returned to owners' },
  ];

  const colorMap = {
    blue:   'bg-blue-50 text-blue-600',
    red:    'bg-red-50 text-red-600',
    green:  'bg-green-50 text-green-600',
    purple: 'bg-purple-50 text-purple-600',
    orange: 'bg-orange-50 text-orange-600',
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-800">Reports & Analytics</h1>
          <p className="text-sm text-slate-400">Platform performance overview</p>
        </div>
        <button
          onClick={() => { setLoading(true); loadAll(); }}
          className="px-4 py-2 text-sm font-medium bg-white border border-slate-200 rounded-xl hover:bg-slate-50 flex items-center gap-2"
        >
          🔄 Refresh
        </button>
      </div>

      {/* Metric cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {metricCards.map((card) => (
          <div key={card.label} className="bg-white rounded-2xl border border-slate-200 p-5 hover:shadow-md transition-shadow">
            <div className={`w-11 h-11 ${colorMap[card.color]} rounded-xl flex items-center justify-center text-xl mb-3`}>
              {card.emoji}
            </div>
            <div className="text-3xl font-bold text-slate-800">{card.value}</div>
            <div className="text-sm font-semibold text-slate-600 mt-1">{card.label}</div>
            <div className="text-xs text-slate-400 mt-0.5">{card.sub}</div>
          </div>
        ))}
      </div>

      {/* Charts row 1 */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* 7-day trend */}
        <div className="bg-white rounded-2xl border border-slate-200 p-5">
          <h3 className="text-sm font-semibold text-slate-700 mb-1">Posts Over Last 7 Days</h3>
          <p className="text-xs text-slate-400 mb-4">Daily item post activity</p>
          <ResponsiveContainer width="100%" height={200}>
            <AreaChart data={trendData} margin={{ top: 4, right: 8, left: -20, bottom: 0 }}>
              <defs>
                <linearGradient id="blueGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#2563EB" stopOpacity={0.15} />
                  <stop offset="95%" stopColor="#2563EB" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
              <XAxis dataKey="date" tick={{ fontSize: 11 }} />
              <YAxis allowDecimals={false} tick={{ fontSize: 11 }} />
              <Tooltip
                contentStyle={{ borderRadius: 12, border: '1px solid #E2E8F0', fontSize: 12 }}
              />
              <Area
                type="monotone"
                dataKey="posts"
                stroke="#2563EB"
                strokeWidth={2}
                fill="url(#blueGrad)"
                dot={{ fill: '#2563EB', r: 3 }}
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Status pie */}
        <div className="bg-white rounded-2xl border border-slate-200 p-5">
          <h3 className="text-sm font-semibold text-slate-700 mb-1">Items by Status</h3>
          <p className="text-xs text-slate-400 mb-4">Current distribution</p>
          {statusData.length > 0 ? (
            <ResponsiveContainer width="100%" height={200}>
              <PieChart>
                <Pie
                  data={statusData}
                  cx="50%"
                  cy="50%"
                  innerRadius={55}
                  outerRadius={85}
                  paddingAngle={3}
                  dataKey="value"
                >
                  {statusData.map((_, i) => (
                    <Cell key={i} fill={BLUE_PALETTE[i % BLUE_PALETTE.length]} />
                  ))}
                </Pie>
                <Tooltip contentStyle={{ borderRadius: 12, border: '1px solid #E2E8F0', fontSize: 12 }} />
                <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize: 12 }} />
              </PieChart>
            </ResponsiveContainer>
          ) : (
            <div className="h-[200px] flex items-center justify-center text-slate-400 text-sm">
              No data yet
            </div>
          )}
        </div>
      </div>

      {/* Charts row 2 */}
      <div className="bg-white rounded-2xl border border-slate-200 p-5">
        <h3 className="text-sm font-semibold text-slate-700 mb-1">Items by Category</h3>
        <p className="text-xs text-slate-400 mb-4">Breakdown of what gets lost most</p>
        {categoryData.length > 0 ? (
          <ResponsiveContainer width="100%" height={220}>
            <BarChart data={categoryData} margin={{ top: 4, right: 8, left: -20, bottom: 0 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
              <XAxis dataKey="name" tick={{ fontSize: 11 }} />
              <YAxis allowDecimals={false} tick={{ fontSize: 11 }} />
              <Tooltip contentStyle={{ borderRadius: 12, border: '1px solid #E2E8F0', fontSize: 12 }} />
              <Bar dataKey="count" radius={[6, 6, 0, 0]}>
                {categoryData.map((_, i) => (
                  <Cell key={i} fill={BLUE_PALETTE[i % BLUE_PALETTE.length]} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        ) : (
          <div className="h-[220px] flex items-center justify-center text-slate-400 text-sm">
            No data yet
          </div>
        )}
      </div>

      {/* Claims summary table */}
      <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden">
        <div className="px-5 py-4 border-b border-slate-100">
          <h3 className="text-sm font-semibold text-slate-700">Claims Summary</h3>
        </div>
        <div className="divide-y divide-slate-100">
          {[
            { label: 'Total Claims Submitted',  value: stats.totalClaims,    color: 'text-slate-800' },
            { label: 'Pending Review',           value: stats.pendingClaims,  color: 'text-orange-600' },
            { label: 'Approved Claims',          value: stats.approvedClaims, color: 'text-green-600' },
            { label: 'Rejected Claims',          value: stats.totalClaims - stats.pendingClaims - stats.approvedClaims, color: 'text-red-500' },
            { label: 'Approval Rate',
              value: stats.totalClaims > 0
                ? `${((stats.approvedClaims / stats.totalClaims) * 100).toFixed(1)}%`
                : '0%',
              color: 'text-blue-600' },
          ].map(({ label, value }) => (
            <div key={label} className="flex justify-between items-center px-5 py-3">
              <span className="text-sm text-slate-500">{label}</span>
              <span className="text-sm font-bold text-slate-800">{value}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
