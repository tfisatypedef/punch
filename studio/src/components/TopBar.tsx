import React from 'react';
import { Search, Radio, UserCheck, Play, Bell } from 'lucide-react';
import { NavTab } from '../types';

interface TopBarProps {
  currentTab: NavTab;
  onTabChange: (tab: NavTab) => void;
  searchQuery: string;
  onSearchChange: (q: string) => void;
  onLoginClick: () => void;
}

export const TopBar: React.FC<TopBarProps> = ({
  currentTab,
  onTabChange,
  searchQuery,
  onSearchChange,
  onLoginClick,
}) => {
  return (
    <header className="h-16 px-4 md:px-6 bg-[#0B0B0C] border-b border-[#232629] flex items-center justify-between sticky top-0 z-40">
      {/* Brand & Main Navigation */}
      <div className="flex items-center space-x-6">
        <button
          id="brand-logo"
          onClick={() => onTabChange('home')}
          className="flex items-center space-x-2.5 group text-left focus:outline-none"
        >
          <div className="w-9 h-9 bg-[#53FC18] rounded-lg flex items-center justify-center font-extrabold text-[#0B0B0C] text-xl shadow-[0_0_12px_rgba(83,252,24,0.3)] group-hover:scale-105 transition-transform">
            P
          </div>
          <span className="font-extrabold text-xl tracking-wider text-white">
            PUNCH
          </span>
        </button>

        <nav className="hidden md:flex items-center space-x-1">
          <button
            id="nav-home"
            onClick={() => onTabChange('home')}
            className={`px-3.5 py-1.5 rounded-md text-sm font-semibold transition-colors ${
              currentTab === 'home'
                ? 'text-white bg-[#171A1C]'
                : 'text-[#9FA6AD] hover:text-white hover:bg-[#171A1C]/50'
            }`}
          >
            Home
          </button>
          <button
            id="nav-browse"
            onClick={() => onTabChange('browse')}
            className={`px-3.5 py-1.5 rounded-md text-sm font-semibold transition-colors ${
              currentTab === 'browse'
                ? 'text-white bg-[#171A1C]'
                : 'text-[#9FA6AD] hover:text-white hover:bg-[#171A1C]/50'
            }`}
          >
            Browse
          </button>
          <button
            id="nav-following"
            onClick={() => onTabChange('following')}
            className={`px-3.5 py-1.5 rounded-md text-sm font-semibold transition-colors ${
              currentTab === 'following'
                ? 'text-white bg-[#171A1C]'
                : 'text-[#9FA6AD] hover:text-white hover:bg-[#171A1C]/50'
            }`}
          >
            Following
          </button>
        </nav>
      </div>

      {/* Global Search Bar */}
      <div className="flex-1 max-w-md mx-4 hidden sm:block">
        <div className="relative">
          <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-[#808A93]" />
          <input
            id="global-search-input"
            type="text"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
            placeholder="Search channels, streams or categories..."
            className="w-full bg-[#171A1C] border border-[#232629] rounded-lg pl-10 pr-4 py-2 text-sm text-[#E9ECED] placeholder-[#808A93] focus:outline-none focus:border-[#53FC18] focus:ring-1 focus:ring-[#53FC18] transition-all"
          />
        </div>
      </div>

      {/* Right Actions */}
      <div className="flex items-center space-x-3">
        <button
          id="btn-notifications"
          className="p-2 text-[#9FA6AD] hover:text-white hover:bg-[#171A1C] rounded-lg transition-colors"
          title="Notifications"
        >
          <Bell className="w-5 h-5" />
        </button>

        <button
          id="btn-login"
          onClick={onLoginClick}
          className="bg-[#53FC18] hover:bg-[#3AD903] text-[#0B0B0C] font-bold px-4 py-2 rounded-lg text-sm transition-all transform active:scale-95 shadow-[0_0_15px_rgba(83,252,24,0.2)]"
        >
          Log in
        </button>
      </div>
    </header>
  );
};
