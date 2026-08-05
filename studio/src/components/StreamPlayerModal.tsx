import React, { useState, useEffect, useRef } from 'react';
import {
  X,
  Eye,
  Heart,
  Share2,
  Volume2,
  VolumeX,
  Play,
  Pause,
  Maximize,
  Radio,
  Send,
  CheckCircle2,
  Settings,
  MessageSquare,
  Sparkles,
  Users
} from 'lucide-react';
import { KickStream, ChatMessage } from '../types';
import { MOCK_CHAT_MESSAGES, SAMPLE_CHAT_POOL } from '../data/mockData';

interface StreamPlayerModalProps {
  stream: KickStream | null;
  onClose: () => void;
  isFollowed: boolean;
  onToggleFollow: (streamerId: string) => void;
}

export const StreamPlayerModal: React.FC<StreamPlayerModalProps> = ({
  stream,
  onClose,
  isFollowed,
  onToggleFollow,
}) => {
  if (!stream) return null;

  const [isPlaying, setIsPlaying] = useState(true);
  const [isMuted, setIsMuted] = useState(false);
  const [volume, setVolume] = useState(80);
  const [quality, setQuality] = useState('1080p60');
  const [viewerCount, setViewerCount] = useState(stream.viewers);
  const [chatMessages, setChatMessages] = useState<ChatMessage[]>(
    MOCK_CHAT_MESSAGES[stream.id] || MOCK_CHAT_MESSAGES['1']
  );
  const [inputMessage, setInputMessage] = useState('');
  const chatBottomRef = useRef<HTMLDivElement>(null);

  // Simulate viewer fluctuation and incoming chat messages
  useEffect(() => {
    const viewerInterval = setInterval(() => {
      const delta = Math.floor(Math.random() * 41) - 20;
      setViewerCount((prev) => Math.max(1, prev + delta));
    }, 4000);

    const chatInterval = setInterval(() => {
      const randomMsg = SAMPLE_CHAT_POOL[Math.floor(Math.random() * SAMPLE_CHAT_POOL.length)];
      const newChat: ChatMessage = {
        id: 'msg-' + Date.now(),
        user: randomMsg.user,
        color: randomMsg.color,
        message: randomMsg.message,
        timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
      };
      setChatMessages((prev) => [...prev.slice(-40), newChat]);
    }, 3000);

    return () => {
      clearInterval(viewerInterval);
      clearInterval(chatInterval);
    };
  }, [stream.id]);

  // Auto scroll chat
  useEffect(() => {
    chatBottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [chatMessages]);

  const handleSendMessage = (e: React.FormEvent) => {
    e.preventDefault();
    if (!inputMessage.trim()) return;

    const userMsg: ChatMessage = {
      id: 'msg-user-' + Date.now(),
      user: 'You (Viewer)',
      color: '#53fc18',
      message: inputMessage.trim(),
      timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
      isSubscriber: true,
    };

    setChatMessages((prev) => [...prev, userMsg]);
    setInputMessage('');
  };

  const formatViewers = (count: number) => {
    return count >= 1000 ? `${(count / 1000).toFixed(1)}k` : count.toLocaleString();
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/90 backdrop-blur-md flex flex-col md:flex-row overflow-hidden animate-in fade-in duration-200">
      {/* Top Header Bar */}
      <div className="md:hidden flex items-center justify-between p-3 bg-[#0b0e14] border-b border-[#1e2638]">
        <div className="flex items-center gap-2">
          <span className="w-2 h-2 rounded-full bg-[#e11d48] animate-ping" />
          <span className="font-bold text-xs text-white uppercase">{stream.streamer} LIVE</span>
        </div>
        <button onClick={onClose} className="p-1 text-[#94a3b8] hover:text-white">
          <X className="w-6 h-6" />
        </button>
      </div>

      {/* Main Stream Content Area */}
      <div className="flex-1 flex flex-col overflow-y-auto bg-[#0b0e14] p-3 md:p-6 space-y-4">
        {/* Video Player Container */}
        <div className="relative aspect-video w-full rounded-2xl overflow-hidden bg-black border border-[#1e2638] shadow-2xl group">
          {/* Simulated Video Feed Image */}
          <img
            src={stream.thumbnailUrl}
            alt={stream.title}
            className={`w-full h-full object-cover transition-opacity duration-300 ${
              isPlaying ? 'opacity-90' : 'opacity-40'
            }`}
          />

          {/* Animated Stream Visualizer / Playing Overlay */}
          {isPlaying && (
            <div className="absolute top-4 right-4 flex items-center gap-1 bg-black/60 backdrop-blur-md px-3 py-1.5 rounded-full border border-white/10">
              <span className="w-1.5 h-4 bg-[#53fc18] animate-[bounce_1s_infinite_100ms]" />
              <span className="w-1.5 h-6 bg-[#53fc18] animate-[bounce_1s_infinite_300ms]" />
              <span className="w-1.5 h-3 bg-[#53fc18] animate-[bounce_1s_infinite_200ms]" />
              <span className="text-xs font-bold text-white ml-1.5">LIVE 60 FPS</span>
            </div>
          )}

          {/* Video Player Custom Controls Overlay */}
          <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-transparent to-black/30 opacity-0 group-hover:opacity-100 transition-opacity p-4 flex flex-col justify-between">
            {/* Top Bar inside player */}
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <span className="bg-[#e11d48] text-white text-[10px] font-extrabold px-2 py-0.5 rounded tracking-wider flex items-center gap-1">
                  <Radio className="w-3 h-3 animate-pulse" />
                  LIVE
                </span>
                <span className="bg-black/70 backdrop-blur-md text-white text-xs font-bold px-2.5 py-1 rounded flex items-center gap-1.5 border border-white/10">
                  <Eye className="w-3.5 h-3.5 text-[#53fc18]" />
                  {formatViewers(viewerCount)}
                </span>
              </div>

              <div className="hidden md:block">
                <button
                  onClick={onClose}
                  className="bg-black/70 hover:bg-black/90 text-white p-2 rounded-full border border-white/20 transition-all cursor-pointer"
                  title="Close stream viewer"
                >
                  <X className="w-5 h-5" />
                </button>
              </div>
            </div>

            {/* Bottom Controls Bar inside player */}
            <div className="flex items-center justify-between gap-4">
              <div className="flex items-center gap-3">
                <button
                  onClick={() => setIsPlaying(!isPlaying)}
                  className="p-2 text-white hover:text-[#53fc18] transition-colors cursor-pointer"
                >
                  {isPlaying ? <Pause className="w-6 h-6" /> : <Play className="w-6 h-6 fill-current" />}
                </button>

                <div className="flex items-center gap-2 group/vol">
                  <button
                    onClick={() => setIsMuted(!isMuted)}
                    className="p-2 text-white hover:text-[#53fc18] transition-colors cursor-pointer"
                  >
                    {isMuted || volume === 0 ? (
                      <VolumeX className="w-5 h-5" />
                    ) : (
                      <Volume2 className="w-5 h-5" />
                    )}
                  </button>
                  <input
                    type="range"
                    min="0"
                    max="100"
                    value={isMuted ? 0 : volume}
                    onChange={(e) => {
                      setVolume(Number(e.target.value));
                      setIsMuted(false);
                    }}
                    className="w-16 accent-[#53fc18] cursor-pointer"
                  />
                </div>
              </div>

              <div className="flex items-center gap-3">
                <select
                  value={quality}
                  onChange={(e) => setQuality(e.target.value)}
                  className="bg-black/70 text-white text-xs font-bold px-2 py-1 rounded border border-white/20 focus:outline-none"
                >
                  <option value="1080p60">1080p60 (Source)</option>
                  <option value="720p60">720p60</option>
                  <option value="480p">480p</option>
                  <option value="Auto">Auto</option>
                </select>

                <button
                  onClick={() => {
                    const el = document.documentElement;
                    if (!document.fullscreenElement) el.requestFullscreen?.();
                    else document.exitFullscreen?.();
                  }}
                  className="p-2 text-white hover:text-[#53fc18] transition-colors cursor-pointer"
                  title="Fullscreen"
                >
                  <Maximize className="w-5 h-5" />
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* Stream & Channel Details */}
        <div className="bg-[#161c2a] border border-[#1e2638] rounded-2xl p-4 md:p-6 space-y-4">
          <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div className="flex items-start gap-3">
              <img
                src={stream.avatarUrl}
                alt={stream.streamer}
                className="w-14 h-14 rounded-full object-cover border-2 border-[#53fc18] shrink-0"
              />
              <div>
                <div className="flex items-center gap-2">
                  <h1 className="text-xl font-extrabold text-white">{stream.streamer}</h1>
                  <CheckCircle2 className="w-5 h-5 text-[#53fc18] fill-[#53fc18]/20" />
                </div>
                <h2 className="text-base font-bold text-[#e1e7ef] mt-0.5">{stream.title}</h2>
                <div className="flex items-center gap-3 text-xs text-[#94a3b8] mt-1.5 flex-wrap">
                  <span className="text-[#53fc18] font-bold">{stream.category}</span>
                  <span>•</span>
                  <span>{(stream.followersCount || 1200000).toLocaleString()} Followers</span>
                  <span>•</span>
                  <span className="flex items-center gap-1 text-white">
                    <Users className="w-3.5 h-3.5 text-[#53fc18]" />
                    {formatViewers(viewerCount)} watching now
                  </span>
                </div>
              </div>
            </div>

            {/* Action Buttons */}
            <div className="flex items-center gap-2 shrink-0">
              <button
                onClick={() => onToggleFollow(stream.id)}
                className={`flex items-center gap-2 px-5 py-2.5 rounded-xl font-extrabold text-sm transition-all cursor-pointer shadow-lg ${
                  isFollowed
                    ? 'bg-[#1e2638] text-white hover:bg-[#28334b] border border-[#3b4764]'
                    : 'bg-[#53fc18] text-[#0b0e14] hover:bg-[#45d413] shadow-[0_0_16px_rgba(83,252,24,0.4)]'
                }`}
              >
                <Heart className={`w-4 h-4 ${isFollowed ? 'fill-current text-[#ec4899]' : ''}`} />
                <span>{isFollowed ? 'Following' : 'Follow'}</span>
              </button>

              <button
                onClick={() => {
                  navigator.clipboard?.writeText?.(window.location.href);
                  alert('Stream link copied to clipboard!');
                }}
                className="p-2.5 text-[#cbd5e1] hover:text-white bg-[#0b0e14] hover:bg-[#1f293d] border border-[#232b3e] rounded-xl transition-colors cursor-pointer"
                title="Share stream"
              >
                <Share2 className="w-5 h-5" />
              </button>
            </div>
          </div>

          {/* Bio & Tags */}
          {stream.bio && (
            <p className="text-sm text-[#94a3b8] pt-2 border-t border-[#232b3e] leading-relaxed">
              {stream.bio}
            </p>
          )}

          {stream.tags && stream.tags.length > 0 && (
            <div className="flex items-center gap-2 flex-wrap">
              {stream.tags.map((tag, idx) => (
                <span
                  key={idx}
                  className="text-xs font-semibold text-[#a0aec0] bg-[#0b0e14] px-3 py-1 rounded-full border border-[#232b3e]"
                >
                  #{tag}
                </span>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* Right Column: Live Chat Window */}
      <div className="w-full md:w-80 lg:w-96 bg-[#0b0e14] border-t md:border-t-0 md:border-l border-[#1e2638] flex flex-col h-80 md:h-auto shrink-0">
        {/* Chat Header */}
        <div className="p-3 border-b border-[#1e2638] flex items-center justify-between bg-[#161c2a]">
          <div className="flex items-center gap-2 text-white font-extrabold text-sm">
            <MessageSquare className="w-4 h-4 text-[#53fc18]" />
            <span>STREAM CHAT</span>
          </div>
          <span className="text-xs font-semibold text-[#53fc18] bg-[#53fc18]/10 px-2 py-0.5 rounded border border-[#53fc18]/20">
            Slow Mode (2s)
          </span>
        </div>

        {/* Chat Messages Feed */}
        <div className="flex-1 overflow-y-auto p-3 space-y-2.5 text-xs font-sans">
          {chatMessages.map((msg) => (
            <div key={msg.id} className="leading-relaxed break-words hover:bg-[#161c2a]/60 p-1 rounded transition-colors">
              <span className="text-[#64748b] mr-2 text-[10px] font-mono">{msg.timestamp}</span>

              {msg.isSubscriber && (
                <span className="inline-block bg-[#53fc18] text-[#0b0e14] font-black text-[9px] px-1 rounded mr-1" title="Subscriber">
                  SUB
                </span>
              )}
              {msg.isMod && (
                <span className="inline-block bg-[#06b6d4] text-black font-black text-[9px] px-1 rounded mr-1" title="Moderator">
                  MOD
                </span>
              )}
              {msg.isVIP && (
                <span className="inline-block bg-[#f59e0b] text-black font-black text-[9px] px-1 rounded mr-1" title="VIP">
                  VIP
                </span>
              )}

              <span className="font-bold mr-1.5" style={{ color: msg.color }}>
                {msg.user}:
              </span>
              <span className="text-[#e2e8f0] font-medium">{msg.message}</span>
            </div>
          ))}
          <div ref={chatBottomRef} />
        </div>

        {/* Chat Input Form */}
        <form onSubmit={handleSendMessage} className="p-3 border-t border-[#1e2638] bg-[#161c2a]">
          <div className="relative flex items-center">
            <input
              type="text"
              placeholder="Send a message..."
              value={inputMessage}
              onChange={(e) => setInputMessage(e.target.value)}
              className="w-full bg-[#0b0e14] text-xs text-white placeholder-[#64748b] pl-3 pr-10 py-2.5 rounded-lg border border-[#232b3e] focus:outline-none focus:border-[#53fc18] transition-all"
            />
            <button
              type="submit"
              disabled={!inputMessage.trim()}
              className="absolute right-2 p-1 text-[#53fc18] disabled:text-[#475569] hover:scale-110 transition-transform cursor-pointer"
            >
              <Send className="w-4 h-4" />
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};
