import React, { useState, useMemo } from 'react';
import { Navbar } from './components/Navbar';
import { Sidebar } from './components/Sidebar';
import { HomeScreen } from './components/HomeScreen';
import { BrowseScreen } from './components/BrowseScreen';
import { FollowingScreen } from './components/FollowingScreen';
import { StreamPlayerModal } from './components/StreamPlayerModal';
import { INITIAL_STREAMS, INITIAL_CATEGORIES } from './data/mockData';
import { KickStream, TabType } from './types';
import { Home, Grid, Heart } from 'lucide-react';

export function App() {
  const [currentTab, setCurrentTab] = useState<TabType>('home');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedStream, setSelectedStream] = useState<KickStream | null>(null);
  const [followedStreamIds, setFollowedStreamIds] = useState<Set<string>>(
    new Set(['1', '2', '5'])
  );
  const [categoryFilter, setCategoryFilter] = useState<string | null>(null);

  // Search filter across streams
  const searchFilteredStreams = useMemo(() => {
    if (!searchQuery.trim()) return INITIAL_STREAMS;
    const q = searchQuery.toLowerCase();
    return INITIAL_STREAMS.filter(
      (s) =>
        s.streamer.toLowerCase().includes(q) ||
        s.title.toLowerCase().includes(q) ||
        s.category.toLowerCase().includes(q) ||
        s.tags.some((t) => t.toLowerCase().includes(q))
    );
  }, [searchQuery]);

  const handleToggleFollow = (streamId: string) => {
    setFollowedStreamIds((prev) => {
      const next = new Set(prev);
      if (next.has(streamId)) next.delete(streamId);
      else next.add(streamId);
      return next;
    });
  };

  const handleSelectCategory = (catName: string) => {
    setCategoryFilter(catName);
    setCurrentTab('browse');
  };

  return (
    <div className="min-h-screen flex flex-col bg-[#0b0e14] text-[#e1e7ef]">
      {/* Top Navbar */}
      <Navbar
        currentTab={currentTab}
        onTabChange={(tab) => {
          setCurrentTab(tab);
          if (tab !== 'browse') setCategoryFilter(null);
        }}
        searchQuery={searchQuery}
        onSearchChange={setSearchQuery}
      />

      {/* Main Shell */}
      <div className="flex-1 flex overflow-hidden">
        {/* Left Sidebar */}
        <Sidebar
          streams={INITIAL_STREAMS}
          categories={INITIAL_CATEGORIES}
          followedIds={followedStreamIds}
          onSelectStream={setSelectedStream}
          onSelectCategory={handleSelectCategory}
        />

        {/* Content Area */}
        <main className="flex-1 overflow-y-auto">
          {searchQuery ? (
            /* Search Results Overlay View */
            <div className="p-4 md:p-6 max-w-[1600px] mx-auto space-y-4">
              <h2 className="text-xl font-bold text-white">
                Search Results for "{searchQuery}"
              </h2>
              {searchFilteredStreams.length > 0 ? (
                <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-5">
                  {searchFilteredStreams.map((s) => (
                    <div
                      key={s.id}
                      onClick={() => setSelectedStream(s)}
                      className="cursor-pointer"
                    >
                      {/* Render live card directly */}
                      <HomeScreen
                        streams={[s]}
                        categories={[]}
                        onSelectStream={setSelectedStream}
                        onSelectCategory={handleSelectCategory}
                        onNavigateBrowse={() => setCurrentTab('browse')}
                      />
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-[#64748b]">No channels or streams matched your search.</p>
              )}
            </div>
          ) : currentTab === 'home' ? (
            <HomeScreen
              streams={INITIAL_STREAMS}
              categories={INITIAL_CATEGORIES}
              onSelectStream={setSelectedStream}
              onSelectCategory={handleSelectCategory}
              onNavigateBrowse={() => setCurrentTab('browse')}
            />
          ) : currentTab === 'browse' ? (
            <BrowseScreen
              streams={INITIAL_STREAMS}
              categories={INITIAL_CATEGORIES}
              onSelectStream={setSelectedStream}
              selectedCategoryFilter={categoryFilter}
              onSelectCategoryFilter={setCategoryFilter}
            />
          ) : (
            <FollowingScreen
              streams={INITIAL_STREAMS}
              followedIds={followedStreamIds}
              onSelectStream={setSelectedStream}
              onToggleFollow={handleToggleFollow}
            />
          )}
        </main>
      </div>

      {/* Mobile Bottom Navigation Bar */}
      <div className="md:hidden sticky bottom-0 z-30 bg-[#0b0e14]/95 backdrop-blur-md border-t border-[#1e2638] flex items-center justify-around p-2">
        <button
          onClick={() => {
            setCurrentTab('home');
            setCategoryFilter(null);
          }}
          className={`flex flex-col items-center gap-1 p-2 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
            currentTab === 'home' ? 'text-[#53fc18]' : 'text-[#94a3b8]'
          }`}
        >
          <Home className="w-5 h-5" />
          <span>Home</span>
        </button>

        <button
          onClick={() => setCurrentTab('browse')}
          className={`flex flex-col items-center gap-1 p-2 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
            currentTab === 'browse' ? 'text-[#53fc18]' : 'text-[#94a3b8]'
          }`}
        >
          <Grid className="w-5 h-5" />
          <span>Browse</span>
        </button>

        <button
          onClick={() => setCurrentTab('following')}
          className={`flex flex-col items-center gap-1 p-2 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
            currentTab === 'following' ? 'text-[#53fc18]' : 'text-[#94a3b8]'
          }`}
        >
          <Heart className="w-5 h-5" />
          <span>Following</span>
        </button>
      </div>

      {/* Interactive Stream Player Modal */}
      {selectedStream && (
        <StreamPlayerModal
          stream={selectedStream}
          onClose={() => setSelectedStream(null)}
          isFollowed={followedStreamIds.has(selectedStream.id)}
          onToggleFollow={handleToggleFollow}
        />
      )}
    </div>
  );
}

export default App;
