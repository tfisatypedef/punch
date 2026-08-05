import React, { useState } from 'react';
import { ChevronLeft, ChevronRight, Radio, Grid, Heart } from 'lucide-react';
import { KickCategory, KickStream } from '../types';

interface SidebarProps {
  streams: KickStream[];
  categories: KickCategory[];
  followedIds: Set<string>;
  onSelectStream: (stream: KickStream) => void;
  onSelectCategory: (categoryName: string) => void;
}

export const Sidebar: React.FC<SidebarProps> = ({
  streams,
  categories,
  followedIds,
  onSelectStream,
  onSelectCategory,
}) => {
  const [collapsed, setCollapsed] = useState(false);

  // Followed streams vs all streams for sidebar
  const followedStreams = streams.filter((s) => followedIds.has(s.id));
  const displayedStreams = followedStreams.length > 0 ? followedStreams : streams.slice(0, 6);

  const formatViewers = (count: number) => {
    if (count >= 1000) return `${(count / 1000).toFixed(1)}k`;
    return count.toString();
  };

  return (
    <aside
      className={`bg-[#0b0e14] border-r border-[#1e2638] flex flex-col transition-all duration-300 z-20 shrink-0 ${
        collapsed ? 'w-16' : 'w-60'
      }`}
    >
      {/* Collapse Toggle */}
      <div className="h-10 px-3 flex items-center justify-between border-b border-[#1e2638]">
        {!collapsed && (
          <span className="text-xs font-bold tracking-wider text-[#64748b] uppercase">
            Navigation
          </span>
        )}
        <button
          onClick={() => setCollapsed(!collapsed)}
          className="p-1.5 text-[#94a3b8] hover:text-white hover:bg-[#161c2a] rounded-md transition-colors cursor-pointer mx-auto"
          title={collapsed ? 'Expand Sidebar' : 'Collapse Sidebar'}
        >
          {collapsed ? <ChevronRight className="w-4 h-4" /> : <ChevronLeft className="w-4 h-4" />}
        </button>
      </div>

      <div className="flex-1 overflow-y-auto py-3 space-y-6">
        {/* Following Channels Section */}
        <div>
          <div className="px-3 mb-2 flex items-center justify-between">
            {!collapsed ? (
              <span className="text-xs font-bold tracking-wider text-[#64748b] uppercase flex items-center gap-1.5">
                <Heart className="w-3.5 h-3.5 text-[#ec4899]" />
                {followedStreams.length > 0 ? 'FOLLOWING' : 'RECOMMENDED'}
              </span>
            ) : (
              <div className="w-full flex justify-center text-[#64748b]" title="Channels">
                <Radio className="w-4 h-4" />
              </div>
            )}
          </div>

          <ul className="space-y-1 px-2">
            {displayedStreams.map((stream) => (
              <li key={stream.id}>
                <button
                  onClick={() => onSelectStream(stream)}
                  className="w-full flex items-center gap-3 p-1.5 rounded-lg hover:bg-[#161c2a] transition-colors group cursor-pointer text-left"
                  title={`${stream.streamer} - ${stream.category} (${formatViewers(stream.viewers)} viewers)`}
                >
                  <div className="relative shrink-0">
                    <img
                      src={stream.avatarUrl}
                      alt={stream.streamer}
                      className="w-8 h-8 rounded-full object-cover border border-[#232b3e] group-hover:border-[#53fc18] transition-colors"
                    />
                    {stream.isLive && (
                      <span className="absolute bottom-0 right-0 w-2.5 h-2.5 bg-[#53fc18] border-2 border-[#0b0e14] rounded-full animate-pulse" />
                    )}
                  </div>

                  {!collapsed && (
                    <div className="flex-1 min-w-0 flex items-center justify-between gap-1">
                      <div className="truncate">
                        <p className="text-sm font-semibold text-white group-hover:text-[#53fc18] transition-colors truncate">
                          {stream.streamer}
                        </p>
                        <p className="text-xs text-[#64748b] truncate">{stream.category}</p>
                      </div>

                      <div className="flex items-center gap-1 shrink-0 text-xs font-semibold text-[#94a3b8]">
                        <span className="w-1.5 h-1.5 rounded-full bg-[#53fc18]" />
                        <span>{formatViewers(stream.viewers)}</span>
                      </div>
                    </div>
                  )}
                </button>
              </li>
            ))}
          </ul>
        </div>

        {/* Top Categories Section */}
        <div>
          <div className="px-3 mb-2 flex items-center justify-between">
            {!collapsed ? (
              <span className="text-xs font-bold tracking-wider text-[#64748b] uppercase flex items-center gap-1.5">
                <Grid className="w-3.5 h-3.5 text-[#53fc18]" />
                CATEGORIES
              </span>
            ) : (
              <div className="w-full flex justify-center text-[#64748b]" title="Categories">
                <Grid className="w-4 h-4" />
              </div>
            )}
          </div>

          <ul className="space-y-1 px-2">
            {categories.slice(0, 8).map((category) => (
              <li key={category.id}>
                <button
                  onClick={() => onSelectCategory(category.name)}
                  className="w-full flex items-center gap-3 p-1.5 rounded-lg hover:bg-[#161c2a] transition-colors group cursor-pointer text-left"
                  title={`${category.name} (${formatViewers(category.viewers)} viewers)`}
                >
                  <div
                    className="w-3 h-3 rounded-full shrink-0 group-hover:scale-125 transition-transform"
                    style={{ backgroundColor: category.color }}
                  />

                  {!collapsed && (
                    <div className="flex-1 min-w-0 flex items-center justify-between gap-1">
                      <span className="text-sm text-[#cbd5e1] group-hover:text-white truncate">
                        {category.name}
                      </span>
                      <span className="text-xs text-[#64748b] font-medium shrink-0">
                        {formatViewers(category.viewers)}
                      </span>
                    </div>
                  )}
                </button>
              </li>
            ))}
          </ul>
        </div>
      </div>
    </aside>
  );
};
