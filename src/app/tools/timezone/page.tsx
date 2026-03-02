"use client";

import { useState, useEffect } from "react";
import { format } from "date-fns";
import { toZonedTime, fromZonedTime } from "date-fns-tz";

const timezones = [
  { id: "America/New_York", label: "New York", flag: "🇺🇸", offset: -5 },
  { id: "America/Los_Angeles", label: "Los Angeles", flag: "🇺🇸", offset: -8 },
  { id: "America/Chicago", label: "Chicago", flag: "🇺🇸", offset: -6 },
  { id: "Europe/London", label: "London", flag: "🇬🇧", offset: 0 },
  { id: "Europe/Paris", label: "Paris", flag: "🇫🇷", offset: 1 },
  { id: "Europe/Berlin", label: "Berlin", flag: "🇩🇪", offset: 1 },
  { id: "Asia/Tokyo", label: "Tokyo", flag: "🇯🇵", offset: 9 },
  { id: "Asia/Shanghai", label: "Shanghai", flag: "🇨🇳", offset: 8 },
  { id: "Asia/Dubai", label: "Dubai", flag: "🇦🇪", offset: 4 },
  { id: "Asia/Singapore", label: "Singapore", flag: "🇸🇬", offset: 8 },
  { id: "Asia/Kolkata", label: "Mumbai", flag: "🇮🇳", offset: 5.5 },
  { id: "Australia/Sydney", label: "Sydney", flag: "🇦🇺", offset: 11 },
  { id: "Pacific/Auckland", label: "Auckland", flag: "🇳🇿", offset: 13 },
  { id: "America/Sao_Paulo", label: "São Paulo", flag: "🇧🇷", offset: -3 },
  { id: "Africa/Cairo", label: "Cairo", flag: "🇪🇬", offset: 2 },
];

export default function TimezonePage() {
  const [selectedZone, setSelectedZone] = useState(timezones[0].id);
  const [inputTime, setInputTime] = useState("12:00");
  const [inputDate, setInputDate] = useState(new Date().toISOString().split("T")[0]);
  const [results, setResults] = useState<Map<string, string>>(new Map());

  useEffect(() => {
    const calculateTimes = () => {
      const inputDateTime = new Date(`${inputDate}T${inputTime}`);
      const newResults = new Map<string, string>();

      timezones.forEach((tz) => {
        try {
          const zonedTime = toZonedTime(inputDateTime, tz.id);
          newResults.set(tz.id, format(zonedTime, "HH:mm, EEE, MMM d"));
        } catch {
          newResults.set(tz.id, "Invalid");
        }
      });

      setResults(newResults);
    };

    calculateTimes();
  }, [inputTime, inputDate]);

  const getCurrentTime = (tzId: string) => {
    const now = new Date();
    try {
      const zonedTime = toZonedTime(now, tzId);
      return format(zonedTime, "HH:mm:ss");
    } catch {
      return "--:--:--";
    }
  };

  const [currentTimes, setCurrentTimes] = useState<Map<string, string>>(new Map());

  useEffect(() => {
    const updateCurrentTimes = () => {
      const newTimes = new Map<string, string>();
      timezones.forEach((tz) => {
        newTimes.set(tz.id, getCurrentTime(tz.id));
      });
      setCurrentTimes(newTimes);
    };

    updateCurrentTimes();
    const interval = setInterval(updateCurrentTimes, 1000);
    return () => clearInterval(interval);
  }, []);

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">🕐 Time Zone Converter</h1>
          <p className="text-gray-600 dark:text-gray-400">Convert time across different time zones</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6 mb-8">
          <h2 className="font-semibold mb-4">Convert from:</h2>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div>
              <label className="block text-sm font-medium mb-2">Date</label>
              <input
                type="date"
                value={inputDate}
                onChange={(e) => setInputDate(e.target.value)}
                className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-2">Time</label>
              <input
                type="time"
                value={inputTime}
                onChange={(e) => setInputTime(e.target.value)}
                className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-2">Time Zone</label>
              <select
                value={selectedZone}
                onChange={(e) => setSelectedZone(e.target.value)}
                className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
              >
                {timezones.map((tz) => (
                  <option key={tz.id} value={tz.id}>
                    {tz.flag} {tz.label}
                  </option>
                ))}
              </select>
            </div>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl overflow-hidden">
          <div className="p-4 bg-gradient-to-r from-blue-600 to-purple-600">
            <h2 className="font-semibold text-white">Time Around the World</h2>
          </div>
          <div className="divide-y divide-gray-200 dark:divide-gray-700">
            {timezones.map((tz) => (
              <div key={tz.id} className="p-4 flex items-center justify-between hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors">
                <div className="flex items-center gap-3">
                  <span className="text-2xl">{tz.flag}</span>
                  <div>
                    <p className="font-medium">{tz.label}</p>
                    <p className="text-sm text-gray-500">{tz.id}</p>
                  </div>
                </div>
                <div className="text-right">
                  <p className="text-xl font-mono font-bold text-blue-600">
                    {results.get(tz.id) || "--:--"}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-blue-50 dark:bg-blue-900/20 rounded-xl">
            <p className="text-sm text-blue-800 dark:text-blue-200">
              💡 All times are shown for the date/time you entered above
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}

function getCurrentTime(tzId: string): string {
  const now = new Date();
  try {
    const zonedTime = toZonedTime(now, tzId);
    return format(zonedTime, "HH:mm:ss");
  } catch {
    return "--:--:--";
  }
}
