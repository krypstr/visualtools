"use client";

import { useState, useEffect, useCallback } from "react";
import { differenceInSeconds, addDays, addHours, addMinutes } from "date-fns";

const backgrounds = [
  "https://images.pexels.com/photos/169647/pexels-photo-169647.jpeg?auto=compress&w=1600",
  "https://images.pexels.com/photos/1388030/pexels-photo-1388030.jpeg?auto=compress&w=1600",
  "https://images.pexels.com/photos/1261728/pexels-photo-1261728.jpeg?auto=compress&w=1600",
  "https://images.pexels.com/photos/1166209/pexels-photo-1166209.jpeg?auto=compress&w=1600",
  "https://images.pexels.com/photos/1366919/pexels-photo-1366919.jpeg?auto=compress&w=1600",
  "https://images.pexels.com/photos/1562/italy-landscape-mountains-nature.jpg?auto=compress&w=1600",
];

const quickOptions = [
  { label: "1 Hour", getValue: () => addHours(new Date(), 1) },
  { label: "2 Hours", getValue: () => addHours(new Date(), 2) },
  { label: "Tomorrow", getValue: () => addDays(new Date(), 1) },
  { label: "1 Week", getValue: () => addDays(new Date(), 7) },
  { label: "1 Month", getValue: () => addDays(new Date(), 30) },
];

export default function CountdownPage() {
  const [title, setTitle] = useState("My Event");
  const [targetDate, setTargetDate] = useState<string>("");
  const [targetTime, setTargetTime] = useState<string>("12:00");
  const [backgroundIndex, setBackgroundIndex] = useState(0);
  const [timeLeft, setTimeLeft] = useState({ days: 0, hours: 0, minutes: 0, seconds: 0 });
  const [isRunning, setIsRunning] = useState(false);

  const calculateTimeLeft = useCallback(() => {
    if (!targetDate) return;
    const target = new Date(`${targetDate}T${targetTime}`);
    const now = new Date();
    const diff = differenceInSeconds(target, now);
    
    if (diff <= 0) {
      setTimeLeft({ days: 0, hours: 0, minutes: 0, seconds: 0 });
      setIsRunning(false);
      return;
    }

    setTimeLeft({
      days: Math.floor(diff / 86400),
      hours: Math.floor((diff % 86400) / 3600),
      minutes: Math.floor((diff % 3600) / 60),
      seconds: diff % 60,
    });
  }, [targetDate, targetTime]);

  useEffect(() => {
    if (!isRunning || !targetDate) return;
    calculateTimeLeft();
    const interval = setInterval(calculateTimeLeft, 1000);
    return () => clearInterval(interval);
  }, [isRunning, targetDate, calculateTimeLeft]);

  const handleStart = () => {
    if (targetDate) {
      setIsRunning(true);
    }
  };

  const handleReset = () => {
    setIsRunning(false);
    setTimeLeft({ days: 0, hours: 0, minutes: 0, seconds: 0 });
  };

  const handleQuickSelect = (getValue: () => Date) => {
    const date = getValue();
    setTargetDate(date.toISOString().split("T")[0]);
    setTargetTime("00:00");
    setIsRunning(true);
  };

  const cycleBackground = () => {
    setBackgroundIndex((prev) => (prev + 1) % backgrounds.length);
  };

  return (
    <main className="min-h-[calc(100vh-4rem)]">
      <div 
        className="min-h-[calc(100vh-4rem)] relative flex items-center justify-center"
        style={{
          backgroundImage: `url(${backgrounds[backgroundIndex]})`,
          backgroundSize: "cover",
          backgroundPosition: "center",
        }}
      >
        <div className="absolute inset-0 bg-black/50" />
        
        <button
          onClick={cycleBackground}
          className="absolute top-4 right-4 p-3 bg-white/20 hover:bg-white/30 rounded-full text-white transition-all"
        >
          <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
          </svg>
        </button>

        <div className="relative z-10 w-full max-w-4xl px-4">
          {!isRunning ? (
            <div className="bg-white/95 dark:bg-gray-900/95 backdrop-blur-sm rounded-3xl p-8 shadow-2xl">
              <h1 className="text-3xl font-bold text-center mb-8">⏱️ Create Countdown</h1>
              
              <div className="space-y-6">
                <div>
                  <label className="block text-sm font-medium mb-2">Event Title</label>
                  <input
                    type="text"
                    value={title}
                    onChange={(e) => setTitle(e.target.value)}
                    className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-800 border-0 focus:ring-2 focus:ring-blue-500"
                    placeholder="My Event"
                  />
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium mb-2">Date</label>
                    <input
                      type="date"
                      value={targetDate}
                      onChange={(e) => setTargetDate(e.target.value)}
                      className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-800 border-0 focus:ring-2 focus:ring-blue-500"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium mb-2">Time</label>
                    <input
                      type="time"
                      value={targetTime}
                      onChange={(e) => setTargetTime(e.target.value)}
                      className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-800 border-0 focus:ring-2 focus:ring-blue-500"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium mb-2">Quick Options</label>
                  <div className="flex flex-wrap gap-2">
                    {quickOptions.map((option) => (
                      <button
                        key={option.label}
                        onClick={() => option.getValue()}
                        className="px-4 py-2 bg-blue-100 dark:bg-blue-900/50 text-blue-700 dark:text-blue-300 rounded-lg hover:bg-blue-200 dark:hover:bg-blue-900 transition-colors"
                      >
                        {option.label}
                      </button>
                    ))}
                  </div>
                </div>

                <button
                  onClick={handleStart}
                  disabled={!targetDate}
                  className="w-full py-4 bg-gradient-to-r from-blue-600 to-purple-600 text-white font-semibold rounded-xl hover:from-blue-700 hover:to-purple-700 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                >
                  Start Countdown
                </button>
              </div>
            </div>
          ) : (
            <div className="text-center text-white">
              <h2 className="text-2xl font-semibold mb-2">{title}</h2>
              <p className="text-white/70 mb-8">
                {targetDate} at {targetTime}
              </p>
              
              <div className="flex justify-center gap-4 sm:gap-8 mb-12">
                <TimeUnit value={timeLeft.days} label="Days" />
                <TimeUnit value={timeLeft.hours} label="Hours" />
                <TimeUnit value={timeLeft.minutes} label="Minutes" />
                <TimeUnit value={timeLeft.seconds} label="Seconds" />
              </div>

              <button
                onClick={handleReset}
                className="px-8 py-3 bg-white/20 hover:bg-white/30 rounded-full font-medium transition-all"
              >
                Reset
              </button>
            </div>
          )}
        </div>
      </div>
    </main>
  );
}

function TimeUnit({ value, label }: { value: number; label: string }) {
  return (
    <div className="flex flex-col items-center">
      <div className="w-20 h-20 sm:w-28 sm:h-28 bg-white/20 backdrop-blur-sm rounded-2xl flex items-center justify-center mb-2">
        <span className="text-3xl sm:text-5xl font-bold">{String(value).padStart(2, "0")}</span>
      </div>
      <span className="text-sm text-white/70 uppercase tracking-wider">{label}</span>
    </div>
  );
}
