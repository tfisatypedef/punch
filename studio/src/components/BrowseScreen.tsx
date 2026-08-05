import React, { useState, useMemo } from 'react';
import { KickCategory, KickStream, BrowseSubTab } from '../types';
import { LiveCard } from './LiveCard';
import { Grid, Radio, ArrowUpDown, Users, Tv } from 'lucide-react';

interface BrowseScreenProps {
  streams: KickStream[];
  categories: KickCategory[];
  onSelectStream: (stream: KickStream) => void;
  selectedCategoryFilter?: string | null;
  onSelectCategoryFilter: (categoryName: string | null) => void;
}

export const BrowseScreen: React.FC<BrowseScreenProps> = ({
  streams,
  categories,
  onSelectStream,
  selectedCategoryFilter,
  onSelectCategoryFilter,
}) => {
  const [activeSubTab, setActiveSubTab] = useState<BrowseSubTab>('livestreams');
  const [sortOrder, setSortOrder] = useState<'high' | 'low' | 'name'>('high');

  // Filter and sort streams
  const filteredStreams = useMemo(() => {
    let list = [...streams];

    if (selectedCategoryFilter) {
      list = list.filter(
        (s) => s.category.toLowerCase() === selectedCategoryFilter.toLowerCase()
      );
    }

    if (sortOrder === 'high') {
      list.sort((a, b) => b.viewers - a.viewers);
    } else if (sortOrder === 'low') {
      list.sort((a, b) => a.viewers - b.viewers);
    } else if (sortOrder === 'name') {
      list.sort((a, b) => a.streamer.localeCompare(b.streamer));
    }

    return list;
  }, [streams, selectedCategoryFilter, sortOrder]);

  const formatViewers = (count: number) => {
    return count >= 1000 ? `${(count / 1000).toFixed(1)}k` : count.toLocaleString();
  };

  return (
    <div className="space-y-6 p-4 md:p-6 max-w-[1600px] mx-auto pb-16">
      {/* Page Title & SubTab Switcher */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl md:text-3xl font-extrabold text-white tracking-tight">Browse</h1>
          <p className="text-sm text-[#94a3b8] mt-1">
            Explore live streams across gaming, IRL, music, and esports
          </p>
        </div>

        {/* SubTab Segmented Button */}
        <div className="flex p-1 rounded-xl bg-[#161c2a] border border-[#232b3e] self-start sm:self-auto">
          <button
            onClick={() => setActiveSubTab('livestreams')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-bold transition-all cursor-pointer ${
              activeSubTab === 'livestreams'
                ? 'bg-[#53fc18] text-[#0b0e14] shadow-md'
                : 'text-[#94a3b8] hover:text-white'
            }`}
          >
            <Radio className="w-4 h-4" />
            <span>Livestreams</span>
          </button>
          <button
            onClick={() => setActiveSubTab('categories')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-bold transition-all cursor-pointer ${
              activeSubTab === 'categories'
                ? 'bg-[#53fc18] text-[#0b0e14] shadow-md'
                : 'text-[#94a3b8] hover:text-white'
            }`}
          >
            <Grid className="w-4 h-4" />
            <span>Categories</span>
          </button>
        </div>
      </div>

      {/* Livestreams View */}
      {activeSubTab === 'livestreams' ? (
        <div className="space-y-6">
          {/* Controls Bar: Sort & Category Filter Pills */}
          <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 bg-[#161c2a] p-3 rounded-xl border border-[#232b3e]">
            {/* Category Pills */}
            <div className="flex items-center gap-2 overflow-x-auto pb-1 md:pb-0 scrollbar-none flex-1">
              <button
                onClick={() => onSelectCategoryFilter(null)}
                className={`px-3.5 py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer shrink-0 ${
                  selectedCategoryFilter === null
                    ? 'bg-[#53fc18] text-[#0b0e14]'
                    : 'bg-[#0b0e14] text-[#cbd5e1] hover:bg-[#1e2638] border border-[#232b3e]'
                }`}
              >
                All Categories
              </button>
              {categories.map((cat) => (
                <button
                  key={cat.id}
                  onClick={() => onSelectCategoryFilter(cat.name)}
                  className={`px-3.5 py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer shrink-0 flex items-center gap-1.5 ${
                    selectedCategoryFilter === cat.name
                      ? 'bg-[#53fc18] text-[#0b0e14]'
                      : 'bg-[#0b0e14] text-[#cbd5e1] hover:bg-[#1e2638] border border-[#232b3e]'
                  }`}
                >
                  <span
                    className="w-2 h-2 rounded-full"
                    style={{ backgroundColor: cat.color }}
                  />
                  <span>{cat.name}</span>
                </button>
              ))}
            </div>

            {/* Sort Dropdown */}
            <div className="flex items-center gap-2 shrink-0">
              <ArrowUpDown className="w-4 h-4 text-[#64748b]" />
              <span className="text-xs font-bold text-[#64748b]">Sort:</span>
              <select
                value={sortOrder}
                onChange={(e) => setSortOrder(e.target.value as any)}
                className="bg-[#0b0e14] text-xs font-bold text-white px-3 py-1.5 rounded-lg border border-[#232b3e] focus:outline-none focus:border-[#53fc18]"
              >
                <option value="high">Viewers (High to Low)</option>
                <option value="low">Viewers (Low to High)</option>
                <option value="name">Streamer Name (A-Z)</option>
              </select>
            </div>
          </div>

          {/* Stream Grid */}
          {filteredStreams.length > 0 ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 2xl:grid-cols-6 gap-5">
              {filteredStreams.map((stream) => (
                <LiveCard key={stream.id} stream={stream} onSelect={onSelectStream} />
              ))}
            </div>
          ) : (
            <div className="py-16 text-center space-y-3 bg-[#161c2a]/50 rounded-2xl border border-[#232b3e]">
              <Tv className="w-10 h-10 text-[#64748b] mx-auto" />
              <h3 className="text-lg font-bold text-white">No livestreams found</h3>
              <p className="text-sm text-[#64748b]">
                Try clearing your category filter or searching for another term
              </p>
              <button
                onClick={() => onSelectCategoryFilter(null)}
                className="mt-2 text-xs font-bold text-[#53fc18] hover:underline"
              >
                Clear Filters
              </button>
            </div>
          )}
        </div>
      ) : (
        /* Categories Grid View */
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
          {categories.map((cat) => (
            <div
              key={cat.id}
              onClick={() => {
                onSelectCategoryFilter(cat.name);
                setActiveSubTab('livestreams');
              }}
              className="group cursor-pointer bg-[#161c2a] rounded-xl overflow-hidden border border-[#232b3e] hover:border-[#53fc18]/60 transition-all hover:scale-[1.02]"
            >
              <div className="relative aspect-[3/4] w-full overflow-hidden bg-[#0b0e14]">
                <img
                  src={cat.bannerUrl}
                  alt={cat.name}
                  className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-[#161c2a] via-[#161c2a]/30 to-transparent opacity-90" />

                {cat.badge && (
                  <span
                    className="absolute top-2 right-2 text-[10px] font-extrabold px-2 py-0.5 rounded text-black uppercase"
                    style={{ backgroundColor: cat.color }}
                  >
                    {cat.badge}
                  </span>
                )}
              </div>

              <div className="p-3">
                <div className="flex items-center gap-2 mb-1">
                  <span
                    className="w-2.5 h-2.5 rounded-full shrink-0"
                    style={{ backgroundColor: cat.color }}
                  />
                  <h3 className="text-sm font-bold text-white group-hover:text-[#53fc18] transition-colors truncate">
                    {cat.name}
                  </h3>
                </div>

                <div className="flex items-center justify-between text-xs text-[#64748b] font-medium pt-1">
                  <span className="flex items-center gap-1 text-[#cbd5e1]">
                    <Users className="w-3 h-3 text-[#53fc18]" />
                    {formatViewers(cat.viewers)}
                  </span>
                  <span>{cat.streamers} channels</span>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
