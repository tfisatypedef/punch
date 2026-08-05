import React from 'react';
import { Eye, CheckCircle2, Play } from 'lucide-react';
import { KickStream } from '../types';

interface LiveCardProps {
  stream: KickStream;
  onSelect: (stream: KickStream) => void;
}

export const LiveCard: React.FC<LiveCardProps> = ({ stream, onSelect }) => {
  const formatViewers = (count: number) => {
    return count >= 1000 ? `${(count / 1000).toFixed(1)}k` : count.toLocaleString();
  };

  return (
    <div
      onClick={() => onSelect(stream)}
      className="group flex flex-col cursor-pointer transition-all duration-200"
    >
      {/* Thumbnail Container */}
      <div className="relative aspect-video w-full rounded-xl overflow-hidden bg-[#161c2a] border border-[#1e2638] group-hover:border-[#53fc18]/60 group-hover:shadow-[0_4px_20px_rgba(83,252,24,0.15)] transition-all">
        <img
          src={stream.thumbnailUrl}
          alt={stream.title}
          className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
          loading="lazy"
        />

        {/* Overlay Dark Gradient */}
        <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-black/30 opacity-60 group-hover:opacity-40 transition-opacity" />

        {/* Hover Play Icon Overlay */}
        <div className="absolute inset-0 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity bg-black/40 backdrop-blur-[2px]">
          <div className="w-12 h-12 rounded-full bg-[#53fc18] text-[#0b0e14] flex items-center justify-center shadow-lg group-hover:scale-110 transition-transform">
            <Play className="w-6 h-6 fill-current ml-0.5" />
          </div>
        </div>

        {/* Top Badges: LIVE Tag & Viewers */}
        <div className="absolute top-2.5 left-2.5 flex items-center gap-2">
          {stream.isLive && (
            <span className="bg-[#e11d48] text-white font-extrabold text-[10px] tracking-wider uppercase px-2 py-0.5 rounded flex items-center gap-1 shadow-md">
              <span className="w-1.5 h-1.5 rounded-full bg-white animate-ping" />
              LIVE
            </span>
          )}
        </div>

        <div className="absolute bottom-2.5 left-2.5 right-2.5 flex items-center justify-between pointer-events-none">
          <span className="bg-black/80 backdrop-blur-md text-white text-xs font-bold px-2 py-1 rounded-md flex items-center gap-1 border border-white/10 shadow-sm">
            <Eye className="w-3.5 h-3.5 text-[#53fc18]" />
            {formatViewers(stream.viewers)}
          </span>

          <span
            className="text-[10px] font-bold px-2 py-0.5 rounded bg-black/70 text-white backdrop-blur-md truncate max-w-[120px]"
            style={{ borderLeft: `3px solid ${stream.accent}` }}
          >
            {stream.category}
          </span>
        </div>
      </div>

      {/* Channel & Details Info */}
      <div className="mt-3 flex gap-3">
        {/* Avatar */}
        <div className="relative shrink-0">
          <img
            src={stream.avatarUrl}
            alt={stream.streamer}
            className="w-10 h-10 rounded-full object-cover border-2 border-[#1e2638] group-hover:border-[#53fc18] transition-colors"
          />
        </div>

        {/* Text */}
        <div className="flex-1 min-w-0">
          <h3 className="text-sm font-bold text-white group-hover:text-[#53fc18] transition-colors line-clamp-1 leading-snug">
            {stream.title}
          </h3>

          <div className="flex items-center gap-1 mt-0.5">
            <span className="text-xs font-semibold text-[#cbd5e1] hover:underline">
              {stream.streamer}
            </span>
            <CheckCircle2 className="w-3.5 h-3.5 text-[#53fc18] fill-[#53fc18]/20" />
          </div>

          <p className="text-xs text-[#64748b] mt-0.5">{stream.category}</p>

          {/* Tags */}
          {stream.tags && stream.tags.length > 0 && (
            <div className="flex items-center gap-1.5 mt-2 flex-wrap">
              {stream.tags.slice(0, 2).map((tag, idx) => (
                <span
                  key={idx}
                  className="text-[10px] font-medium text-[#94a3b8] bg-[#161c2a] hover:bg-[#1e2638] px-2 py-0.5 rounded-full border border-[#232b3e]"
                >
                  {tag}
                </span>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
