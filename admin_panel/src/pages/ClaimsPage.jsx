import { useEffect, useState } from 'react';
import {
  collection, query, orderBy, onSnapshot,
  doc, updateDoc, deleteDoc,
} from 'firebase/firestore';
import { db } from '../firebase';
import { formatDistanceToNow, format } from 'date-fns';

const STATUS_FILTERS = ['all', 'pending', 'approved', 'rejected'];

export default function ClaimsPage() {
  const [claims, setClaims]       = useState([]);
  const [loading, setLoading]     = useState(true);
  const [filter, setFilter]       = useState('all');
  const [search, setSearch]       = useState('');
  const [actionLoading, setAction] = useState(null);
  const [proofModal, setProofModal] = useState(null); // url string

  useEffect(() => {
    const unsub = onSnapshot(
      query(collection(db, 'claims'), orderBy('createdAt', 'desc')),
      (snap) => {
        setClaims(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
        setLoading(false);
      },
    );
    return unsub;
  }, []);

  const filtered = claims.filter((c) => {
    if (filter !== 'all' && c.status !== filter) return false;
    if (search) {
      const q = search.toLowerCase();
      return (
        c.itemTitle?.toLowerCase().includes(q) ||
        c.claimedByName?.toLowerCase().includes(q) ||
        c.message?.toLowerCase().includes(q)
      );
    }
    return true;
  });

  const updateStatus = async (claimId, status) => {
    const key = claimId + '_' + status;
    setAction(key);
    await updateDoc(doc(db, 'claims', claimId), { status });
    setAction(null);
  };

  const deleteClaim = async (id) => {
    if (!window.confirm('Delete this claim permanently?')) return;
    setAction(id + '_del');
    await deleteDoc(doc(db, 'claims', id));
    setAction(null);
  };

  const counts = {
    all: claims.length,
    pending: claims.filter((c) => c.status === 'pending').length,
    approved: claims.filter((c) => c.status === 'approved').length,
    rejected: claims.filter((c) => c.status === 'rejected').length,
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex items-center justify-between flex-wrap gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-800">Claims</h1>
          <p className="text-sm text-slate-400">{filtered.length} claims shown</p>
        </div>
        <div className="flex gap-2 flex-wrap">
          <StatPill label="Pending" value={counts.pending} color="orange" />
          <StatPill label="Approved" value={counts.approved} color="green" />
          <StatPill label="Rejected" value={counts.rejected} color="red" />
        </div>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-2xl border border-slate-200 p-4 flex flex-wrap gap-3 items-center">
        <div className="relative flex-1 min-w-52">
          <span className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400 text-sm">🔍</span>
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search by item, claimant, or message..."
            className="w-full pl-9 pr-3 py-2 text-sm border border-slate-200 rounded-xl focus:outline-none focus:border-blue-500"
          />
        </div>
        <div className="flex gap-2 flex-wrap">
          {STATUS_FILTERS.map((s) => (
            <button
              key={s}
              onClick={() => setFilter(s)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors ${
                filter === s ? 'bg-blue-600 text-white' : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
              }`}
            >
              {s.charAt(0).toUpperCase() + s.slice(1)}
              {s !== 'all' && counts[s] > 0 && (
                <span className={`ml-1.5 px-1.5 py-0.5 rounded-full text-xs ${
                  filter === s ? 'bg-white/20' : 'bg-slate-200'
                }`}>{counts[s]}</span>
              )}
            </button>
          ))}
        </div>
      </div>

      {/* Claims list */}
      <div className="space-y-3">
        {loading && (
          <div className="bg-white rounded-2xl border border-slate-200 p-6 space-y-3">
            {[...Array(4)].map((_, i) => (
              <div key={i} className="h-24 bg-slate-100 rounded-xl animate-pulse" />
            ))}
          </div>
        )}

        {!loading && filtered.length === 0 && (
          <div className="bg-white rounded-2xl border border-slate-200 py-16 text-center">
            <div className="text-4xl mb-3">✋</div>
            <p className="text-slate-500 text-sm">No claims found</p>
          </div>
        )}

        {filtered.map((claim) => (
          <ClaimCard
            key={claim.id}
            claim={claim}
            actionLoading={actionLoading}
            onApprove={() => updateStatus(claim.id, 'approved')}
            onReject={() => updateStatus(claim.id, 'rejected')}
            onDelete={() => deleteClaim(claim.id)}
            onViewProof={() => setProofModal(claim.proofUrl)}
          />
        ))}
      </div>

      {/* Proof modal */}
      {proofModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60"
          onClick={() => setProofModal(null)}
        >
          <div className="relative max-w-lg w-full" onClick={(e) => e.stopPropagation()}>
            <button
              onClick={() => setProofModal(null)}
              className="absolute -top-10 right-0 text-white text-sm hover:text-slate-300"
            >
              ✕ Close
            </button>
            {proofModal.endsWith('.pdf') ? (
              <iframe src={proofModal} className="w-full h-96 rounded-2xl" title="proof" />
            ) : (
              <img src={proofModal} alt="proof" className="w-full rounded-2xl shadow-2xl" />
            )}
          </div>
        </div>
      )}
    </div>
  );
}

function ClaimCard({ claim, actionLoading, onApprove, onReject, onDelete, onViewProof }) {
  const [expanded, setExpanded] = useState(false);
  const isLoading = (suffix) => actionLoading === claim.id + '_' + suffix;

  return (
    <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden">
      <div className="p-5">
        <div className="flex items-start justify-between gap-4 flex-wrap">
          {/* Left: info */}
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 flex-wrap mb-2">
              <div className="w-8 h-8 rounded-xl bg-blue-600 flex items-center justify-center text-white font-bold text-sm flex-shrink-0">
                {claim.claimedByName?.[0]?.toUpperCase() ?? 'U'}
              </div>
              <span className="font-semibold text-slate-800">{claim.claimedByName}</span>
              <span className="text-slate-400 text-xs">claimed</span>
              <span className="font-semibold text-blue-600 text-sm truncate max-w-[180px]">
                "{claim.itemTitle}"
              </span>
            </div>

            <p className={`text-sm text-slate-600 leading-relaxed ${expanded ? '' : 'line-clamp-2'}`}>
              {claim.message}
            </p>
            {claim.message?.length > 120 && (
              <button
                onClick={() => setExpanded(!expanded)}
                className="text-xs text-blue-500 hover:text-blue-700 mt-1"
              >
                {expanded ? 'Show less' : 'Read more'}
              </button>
            )}

            <div className="flex items-center gap-4 mt-3 flex-wrap">
              {claim.proofUrl && (
                <button
                  onClick={onViewProof}
                  className="text-xs text-blue-600 hover:text-blue-800 flex items-center gap-1 font-medium"
                >
                  📎 View Proof
                </button>
              )}
              <span className="text-xs text-slate-400 flex items-center gap-1">
                🕐 {claim.createdAt?.toDate
                  ? formatDistanceToNow(claim.createdAt.toDate(), { addSuffix: true })
                  : '—'}
              </span>
              {claim.createdAt?.toDate && (
                <span className="text-xs text-slate-300">
                  {format(claim.createdAt.toDate(), 'dd MMM yyyy')}
                </span>
              )}
            </div>
          </div>

          {/* Right: status + actions */}
          <div className="flex flex-col items-end gap-2 flex-shrink-0">
            <ClaimStatusBadge status={claim.status} />

            <div className="flex gap-1.5 flex-wrap justify-end">
              {claim.status === 'pending' && (
                <>
                  <button
                    onClick={onApprove}
                    disabled={!!actionLoading}
                    className="px-3 py-1.5 text-xs font-semibold bg-green-600 text-white rounded-lg hover:bg-green-700 disabled:opacity-50 flex items-center gap-1"
                  >
                    {isLoading('approved') ? '…' : '✓ Approve'}
                  </button>
                  <button
                    onClick={onReject}
                    disabled={!!actionLoading}
                    className="px-3 py-1.5 text-xs font-semibold bg-red-50 text-red-600 border border-red-200 rounded-lg hover:bg-red-100 disabled:opacity-50"
                  >
                    {isLoading('rejected') ? '…' : '✗ Reject'}
                  </button>
                </>
              )}
              {claim.status === 'approved' && (
                <button
                  onClick={() => onReject()}
                  disabled={!!actionLoading}
                  className="px-3 py-1.5 text-xs font-semibold bg-orange-50 text-orange-600 rounded-lg hover:bg-orange-100 disabled:opacity-50"
                >
                  Revoke
                </button>
              )}
              {claim.status === 'rejected' && (
                <button
                  onClick={() => onApprove()}
                  disabled={!!actionLoading}
                  className="px-3 py-1.5 text-xs font-semibold bg-green-50 text-green-600 rounded-lg hover:bg-green-100 disabled:opacity-50"
                >
                  Re-approve
                </button>
              )}
              <button
                onClick={onDelete}
                disabled={!!actionLoading}
                className="px-3 py-1.5 text-xs font-semibold bg-slate-100 text-slate-500 rounded-lg hover:bg-red-50 hover:text-red-600 disabled:opacity-50"
              >
                {isLoading('del') ? '…' : 'Delete'}
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function ClaimStatusBadge({ status }) {
  const map = {
    pending:  'bg-orange-50 text-orange-600 border border-orange-200',
    approved: 'bg-green-50 text-green-600 border border-green-200',
    rejected: 'bg-red-50 text-red-500 border border-red-200',
  };
  const emoji = { pending: '⏳', approved: '✅', rejected: '❌' };
  return (
    <span className={`px-2.5 py-1 rounded-full text-xs font-semibold flex items-center gap-1 ${map[status] ?? 'bg-slate-100 text-slate-500'}`}>
      {emoji[status]} {status?.charAt(0).toUpperCase() + status?.slice(1)}
    </span>
  );
}

function StatPill({ label, value, color }) {
  const colors = {
    orange: 'bg-orange-50 text-orange-600',
    green:  'bg-green-50 text-green-600',
    red:    'bg-red-50 text-red-600',
  };
  return (
    <div className={`px-3 py-1.5 rounded-xl text-xs font-semibold ${colors[color]}`}>
      {value} {label}
    </div>
  );
}
