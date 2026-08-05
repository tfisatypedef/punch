import React from 'react';
import { KickStream } from '../types';
import { LiveCard } from './LiveCard';
import { Heart, UserPlus, Radio, CheckCircle2 } from 'lucide-react';

interface FollowingScreenProps {
  streams: KickStream[];
  followedIds: Set<string>;
  onSelectStream: (stream: KickStream) => void;
  onToggleFollow: (streamerId: string) => void;
}

export const FollowingScreen: React.FC<FollowingScreenProps> = ({
  streams,
  followedIds,
  onSelectStream,
  onToggleFollow,
}) => {
  const followedStreams = streams.filter((s) => followedIds.has(s.id));
  const suggestedStreams = streams.filter((s) => !followedIds.has(s.id));

  return (
    <div className="space-y-8 p-4 md:p-6 max-w-[1600px] mx-auto pb-16">
      {/* Page Title */}
      <div>
        <h1 className="text-2xl md:text-3xl font-extrabold text-white tracking-tight flex items-center gap-2">
          <Heart className="w-7 h-7 text-[#ec4899] fill-[#ec4899]" />
          Following
        </h1>
        <p className="text-sm text-[#94a3b8] mt-1">
          Stay updated with your favorite streamers and creators
        </p>
      </div>

      {/* Followed Channels Live Grid */}
      <section className="space-y-4">
        <h2 className="text-lg font-bold text-white flex items-center gap-2">
          <Radio className="w-5 h-5 text-[#53fc18] animate-pulse" />
          Live Channels You Follow ({followedStreams.length})
        </h2>

        {followedStreams.length > 0 ? (
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-5">
            {followedStreams.map((stream) => (
              <LiveCard key={stream.id} stream={stream} onSelect={onSelectStream} />
            ))}
          </div>
        ) : (
          <div className="p-8 text-center bg-[#161c2a] rounded-2xl border border-[#232b3e] space-y-3">
            <UserPlus className="w-10 h-10 text-[#53fc18] mx-auto" />
            <h3 className="text-base font-bold text-white">You aren't following any live streams yet</h3>
            <p className="text-xs text-[#64748b] max-w-md mx-auto">
              Follow creators to see their streams here whenever they go live!
            </p>
          </div>
        )}
      </section>

      {/* Suggested Streamers to Follow */}
      <section className="space-y-4">
        <h2 className="text-lg font-bold text-white">Suggested Creators to Follow</h2>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {suggestedStreams.slice(0, 6).map((stream) => (
            <div
              key={stream.id}
              className="flex items-center justify-between p-4 bg-[#161c2a] rounded-xl border border-[#232b3e] hover:border-[#53fc18]/40 transition-all"
            >
              <div
                onClick={() => onSelectStream(stream)}
                className="flex items-center gap-3 cursor-pointer min-w-0"
              >
                <img
                  src={stream.avatarUrl}
                  alt={stream.streamer}
                  className="w-12 h-12 rounded-full object-cover border-2 border-[#53fc18]"
                />
                <div className="min-w-0">
                  <div className="flex items-center gap-1">
                    <h3 className="text-sm font-bold text-white truncate">{stream.streamer}</h3>
                    <CheckCircle2 className="w-4 h-4 text-[#53fc18] fill-[#53fc18]/20 shrink-0" />
                  </div>
                  <p className="text-xs text-[#53fc18] font-semibold">{stream.category}</p>
                  <p className="text-xs text-[#64748b] truncate">{stream.title}</p>
                </div>
              </div>

              <button
                onClick={() => onToggleFollow(stream.id)}
                className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#53fc18] text-[#0b0e14] font-extrabold text-xs hover:bg-[#45d413] transition-all cursor-pointer shrink-0 ml-2"
              >
                <Heart className="w-3.5 h-3.5 fill-current" />
                <span>Follow</span>
              </button>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};
