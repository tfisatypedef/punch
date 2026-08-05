import React, { useState } from 'react';
import { X, Lock, Mail, User, ShieldCheck } from 'lucide-react';

interface LoginModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export const LoginModal: React.FC<LoginModalProps> = ({ isOpen, onClose }) => {
  if (!isOpen) return null;

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitted, setSubmitted] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitted(true);
    setTimeout(() => {
      setSubmitted(false);
      onClose();
    }, 1500);
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/80 backdrop-blur-sm flex items-center justify-center p-4">
      <div className="bg-[#171A1C] border border-[#232629] rounded-2xl w-full max-w-md p-6 relative shadow-2xl">
        <button
          id="close-login-modal-btn"
          onClick={onClose}
          className="absolute top-4 right-4 text-[#808A93] hover:text-white p-1 rounded-lg hover:bg-[#232629] transition-colors"
        >
          <X className="w-5 h-5" />
        </button>

        <div className="text-center mb-6">
          <div className="w-12 h-12 bg-[#53FC18] rounded-xl flex items-center justify-center font-extrabold text-[#0B0B0C] text-2xl mx-auto mb-3 shadow-[0_0_20px_rgba(83,252,24,0.3)]">
            P
          </div>
          <h2 className="text-xl font-extrabold text-white">Log in to PUNCH</h2>
          <p className="text-xs text-[#808A93] mt-1">
            Access your followed channels, custom chat badges, and subscriptions
          </p>
        </div>

        {submitted ? (
          <div className="py-8 text-center space-y-3">
            <ShieldCheck className="w-12 h-12 text-[#53FC18] mx-auto animate-bounce" />
            <p className="text-sm font-bold text-white">Logged in successfully!</p>
            <p className="text-xs text-[#808A93]">Welcome back to PUNCH</p>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="block text-xs font-semibold text-[#808A93] mb-1">
                Email or Username
              </label>
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-[#808A93]" />
                <input
                  id="login-email-input"
                  type="text"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="name@example.com"
                  className="w-full bg-[#0B0B0C] border border-[#232629] rounded-xl pl-9 pr-4 py-2.5 text-xs text-white placeholder-[#606971] focus:outline-none focus:border-[#53FC18]"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold text-[#808A93] mb-1">
                Password
              </label>
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-[#808A93]" />
                <input
                  id="login-password-input"
                  type="password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="w-full bg-[#0B0B0C] border border-[#232629] rounded-xl pl-9 pr-4 py-2.5 text-xs text-white placeholder-[#606971] focus:outline-none focus:border-[#53FC18]"
                />
              </div>
            </div>

            <button
              id="submit-login-btn"
              type="submit"
              className="w-full bg-[#53FC18] hover:bg-[#3AD903] text-[#0B0B0C] font-extrabold py-2.5 rounded-xl text-xs transition-all shadow-[0_0_15px_rgba(83,252,24,0.2)] mt-2"
            >
              Log In
            </button>
          </form>
        )}
      </div>
    </div>
  );
};
