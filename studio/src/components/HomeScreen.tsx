import React from 'react';
import { KickCategory, KickStream } from '../types';
import { FeaturedHero } from './FeaturedHero';
import { LiveCard } from './LiveCard';
import { Flame, Sparkles, ChevronRight } from 'lucide-react';

interface HomeScreenProps {
  streams: KickStream[];
  categories: KickCategory[];
  onSelectStream: (stream: KickStream) => void;
  onSelectCategory: (categoryName: string) => void;
  onNavigateBrowse: () => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  streams,
  categories,
  onSelectStream,
  onSelectCategory,
  onNavigateBrowse,
}) => {
  const featuredStream = streams[0] || streams[0];

  return (
    <div className="space-y-8 p-4 md:p-6 max-w-[1600px] mx-auto pb-16">
      {/* Featured Hero Banner */}
      {featuredStream && (
        <FeaturedHero stream={featuredStream} onSelect={onSelectStream} />
      )}

      {/* Top Live Categories Section */}
      <section className="space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-lg md:text-xl font-extrabold text-white flex items-center gap-2">
            <Flame className="w-5 h-5 text-[#ff6b00]" />
            Top Live Categories
          </h2>
          <button
            onClick={onNavigateBrowse}
            className="text-xs font-bold text-[#53fc18] hover:underline flex items-center gap-1 cursor-pointer"
          >
            <span>View All</span>
            <ChevronRight className="w-4 h-4" />
          </button>
        </div>

        {/* Categories Horizontal Scroll */}
        <div className="flex items-center gap-2 overflow-x-auto pb-2 scrollbar-none">
          {categories.map((cat) => (
            <button
              key={cat.id}
              onClick={() => onSelectCategory(cat.name)}
              className="flex items-center gap-2 px-3.5 py-2 rounded-xl bg-[#161c2a] hover:bg-[#1e2638] border border-[#232b3e] text-xs font-bold text-white shrink-0 transition-all hover:scale-105 cursor-pointer"
            >
              <span
                className="w-2.5 h-2.5 rounded-full"
                style={{ backgroundColor: cat.color }}
              />
              <span>{cat.name}</span>
            </button>
          ))}
        </div>
      </section>

      {/* Recommended Streams Grid */}
      <section className="space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="text-lg md:text-xl font-extrabold text-white flex items-center gap-2">
            <Sparkles className="w-5 h-5 text-[#53fc18]" />
            Recommended Live Streams
          </h2>
          <span className="text-xs text-[#64748b] font-semibold">
            {streams.length} Streams Live Now
          </span>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 2xl:grid-cols-6 gap-5">
          {streams.map((stream) => (
            <LiveCard key={stream.id} stream={stream} onSelect={onSelectStream} />
          ))}
        </div>
      </section>
    </div>
  );
};
