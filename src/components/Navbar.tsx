"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState, useRef, useEffect } from "react";

const tools = [
  { name: "World Clock", href: "/tools/world-clock", icon: "🌍" },
  { name: "Countdown", href: "/tools/countdown", icon: "⏱️" },
  { name: "Stopwatch", href: "/tools/stopwatch", icon: "⏲️" },
  { name: "Time Zone", href: "/tools/timezone", icon: "🕐" },
  { name: "Unit Converter", href: "/tools/unit-converter", icon: "📐" },
  { name: "Date Calculator", href: "/tools/date-calculator", icon: "📅" },
  { name: "Age Calculator", href: "/tools/age-calculator", icon: "🎂" },
  { name: "Password", href: "/tools/password-generator", icon: "🔐" },
  { name: "QR Code", href: "/tools/qr-generator", icon: "📱" },
];

export default function Navbar() {
  const pathname = usePathname();
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const [isDropdownOpen, setIsDropdownOpen] = useState(false);
  const dropdownRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setIsDropdownOpen(false);
      }
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  return (
    <header className="sticky top-0 z-50 bg-white/90 dark:bg-gray-900/90 backdrop-blur-md border-b border-gray-200 dark:border-gray-700">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-16">
          <Link href="/" className="flex items-center gap-2">
            <span className="text-2xl">✨</span>
            <span className="text-xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">
              VisualTools
            </span>
          </Link>

          <nav className="hidden md:flex items-center gap-1">
            {tools.slice(0, 5).map((tool) => (
              <Link
                key={tool.href}
                href={tool.href}
                className={`px-3 py-2 rounded-lg text-sm font-medium transition-all ${
                  pathname === tool.href
                    ? "bg-blue-100 dark:bg-blue-900/50 text-blue-700 dark:text-blue-300"
                    : "text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800"
                }`}
              >
                <span className="mr-1">{tool.icon}</span>
                {tool.name}
              </Link>
            ))}
            <div className="relative" ref={dropdownRef}>
              <button
                onClick={() => setIsDropdownOpen(!isDropdownOpen)}
                className={`px-3 py-2 rounded-lg text-sm font-medium transition-all ${
                  isDropdownOpen ? "bg-gray-100 dark:bg-gray-800" : ""
                } text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800`}
              >
                More ▾
              </button>
              {isDropdownOpen && (
                <div className="absolute top-full right-0 mt-2 w-48 bg-white dark:bg-gray-800 rounded-xl shadow-lg border border-gray-200 dark:border-gray-700 py-2">
                  {tools.slice(5).map((tool) => (
                    <Link
                      key={tool.href}
                      href={tool.href}
                      onClick={() => setIsDropdownOpen(false)}
                      className={`block px-4 py-2 text-sm transition-colors ${
                        pathname === tool.href
                          ? "bg-blue-100 dark:bg-blue-900/50 text-blue-700 dark:text-blue-300"
                          : "text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
                      }`}
                    >
                      <span className="mr-2">{tool.icon}</span>
                      {tool.name}
                    </Link>
                  ))}
                </div>
              )}
            </div>
          </nav>

          <button
            onClick={() => setIsMenuOpen(!isMenuOpen)}
            className="md:hidden p-2 rounded-lg text-gray-600 dark:text-gray-300"
          >
            <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              {isMenuOpen ? (
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
              ) : (
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 6h16M4 12h16M4 18h16" />
              )}
            </svg>
          </button>
        </div>
      </div>

      {isMenuOpen && (
        <div className="md:hidden border-t border-gray-200 dark:border-gray-700 px-4 py-3 space-y-1">
          {tools.map((tool) => (
            <Link
              key={tool.href}
              href={tool.href}
              onClick={() => setIsMenuOpen(false)}
              className={`block px-4 py-2 rounded-lg text-sm font-medium ${
                pathname === tool.href
                  ? "bg-blue-100 dark:bg-blue-900/50 text-blue-700 dark:text-blue-300"
                  : "text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800"
              }`}
            >
              <span className="mr-2">{tool.icon}</span>
              {tool.name}
            </Link>
          ))}
        </div>
      )}
    </header>
  );
}
