import React from 'react';
import { Eye, Play, Sparkles, CheckCircle2 } from 'lucide-react';
import { KickStream } from '../types';

interface FeaturedHeroProps {
  stream: KickStream;
  onSelect: (stream: KickStream) => void;
}

export const FeaturedHero: React.FC<FeaturedHeroProps> = ({ stream, onSelect }) => {
  const formatViewers = (count: number) => {
    return count >= 1000 ? `${(count / 1000).toFixed(1)}k` : count.toLocaleString();
  };

  return (
    <div className="relative w-full rounded-2xl overflow-hidden border border-[#1e2638] bg-[#0b0e14] shadow-2xl group">
      {/* Background Image with Dark Vignette */}
      <div className="absolute inset-0 z-0">
        <img
          src={stream.thumbnailUrl}
          alt={stream.title}
          className="w-full h-full object-cover object-center opacity-40 group-hover:scale-105 transition-transform duration-700"
        />
        <div
          className="absolute inset-0"
          style={{
            background: `linear-gradient(90deg, #0b0e14 0%, rgba(11, 14, 20, 0.85) 45%, rgba(11, 14, 20, 0.4) 100%), linear-gradient(180deg, rgba(11,14,20,0.2) 0%, #0b0e14 100%)`,
          }}
        />
      </div>

      {/* Content */}
      <div className="relative z-10 p-6 md:p-8 flex flex-col justify-between min-h-[260px] md:min-h-[300px]">
        {/* Top Featured Badge */}
        <div className="flex items-center gap-3">
          <span className="bg-[#53fc18] text-[#0b0e14] font-extrabold text-xs tracking-wider uppercase px-3 py-1 rounded-md flex items-center gap-1.5 shadow-[0_0_12px_rgba(83,252,24,0.4)]">
            <Sparkles className="w-3.5 h-3.5 fill-current" />
            FEATURED STREAM
          </span>
          <span className="text-xs font-bold text-[#cbd5e1] bg-black/60 backdrop-blur-md px-3 py-1 rounded-md border border-white/10">
            {stream.category}
          </span>
        </div>

        {/* Hero Info */}
        <div className="max-w-2xl my-4 space-y-2">
          <div className="flex items-center gap-2">
            <img
              src={stream.avatarUrl}
              alt={stream.streamer}
              className="w-8 h-8 rounded-full object-cover border-2 border-[#53fc18]"
            />
            <h2 className="text-xl md:text-2xl font-extrabold text-white flex items-center gap-1.5">
              {stream.streamer}
              <CheckCircle2 className="w-5 h-5 text-[#53fc18] fill-[#53fc18]/20" />
            </h2>
          </div>

          <h1 className="text-xl md:text-3xl font-extrabold text-white line-clamp-2 leading-tight tracking-tight drop-shadow-md">
            {stream.title}
          </h1>

          <div className="flex items-center gap-4 text-sm font-semibold text-[#cbd5e1] pt-1">
            <span className="flex items-center gap-1.5 text-white bg-black/50 px-3 py-1 rounded-full border border-white/10">
              <Eye className="w-4 h-4 text-[#53fc18]" />
              {formatViewers(stream.viewers)} Viewers
            </span>
            <span className="text-xs text-[#94a3b8]">{stream.startedAt}</span>
          </div>
        </div>

        {/* Action Button */}
        <div className="pt-2">
          <button
            onClick={() => onSelect(stream)}
            className="flex items-center gap-2.5 bg-[#53fc18] hover:bg-[#45d413] text-[#0b0e14] font-extrabold px-6 py-3 rounded-xl shadow-[0_0_20px_rgba(83,252,24,0.4)] hover:shadow-[0_0_28px_rgba(83,252,24,0.6)] transition-all cursor-pointer group/btn"
          >
            <Play className="w-5 h-5 fill-current group-hover/btn:scale-110 transition-transform" />
            <span>Watch Stream Now</span>
          </button>
        </div>
      </div>
    </div>
  );
};
