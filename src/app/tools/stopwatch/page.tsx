"use client";

import { useState, useEffect, useRef } from "react";

interface Lap {
  id: number;
  time: number;
  lapTime: number;
}

export default function StopwatchPage() {
  const [time, setTime] = useState(0);
  const [isRunning, setIsRunning] = useState(false);
  const [laps, setLaps] = useState<Lap[]>([]);
  const intervalRef = useRef<NodeJS.Timeout | null>(null);
  const startTimeRef = useRef<number>(0);
  const lapsRef = useRef<number[]>([]);

  useEffect(() => {
    if (isRunning) {
      startTimeRef.current = Date.now() - time;
      intervalRef.current = setInterval(() => {
        setTime(Date.now() - startTimeRef.current);
      }, 10);
    } else if (intervalRef.current) {
      clearInterval(intervalRef.current);
    }
    return () => {
      if (intervalRef.current) clearInterval(intervalRef.current);
    };
  }, [isRunning]);

  const formatTime = (ms: number) => {
    const hours = Math.floor(ms / 3600000);
    const minutes = Math.floor((ms % 3600000) / 60000);
    const seconds = Math.floor((ms % 60000) / 1000);
    const centiseconds = Math.floor((ms % 1000) / 10);
    return { hours, minutes, seconds, centiseconds };
  };

  const { hours, minutes, seconds, centiseconds } = formatTime(time);

  const handleStart = () => {
    setIsRunning(true);
  };

  const handlePause = () => {
    setIsRunning(false);
  };

  const handleReset = () => {
    setIsRunning(false);
    setTime(0);
    setLaps([]);
    lapsRef.current = [];
  };

  const handleLap = () => {
    if (!isRunning) return;
    const lapTime = time;
    lapsRef.current.push(lapTime);
    const lap: Lap = {
      id: lapsRef.current.length,
      time: lapTime,
      lapTime: lapTime - (lapsRef.current[lapsRef.current.length - 2] || 0),
    };
    setLaps([lap, ...laps]);
  };

  const formatDisplay = (val: number, pad = 2) => String(val).padStart(pad, "0");

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-2xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">⏲️ Stopwatch</h1>
          <p className="text-gray-600 dark:text-gray-400">Track time with precision</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-8 mb-8">
          <div className="text-center mb-8">
            <div className="text-6xl sm:text-7xl font-mono font-bold tracking-wider mb-2">
              <span className="text-blue-600">{formatDisplay(hours)}</span>
              <span className="text-gray-400">:</span>
              <span className="text-blue-600">{formatDisplay(minutes)}</span>
              <span className="text-gray-400">:</span>
              <span className="text-blue-600">{formatDisplay(seconds)}</span>
              <span className="text-gray-400 text-4xl">.</span>
              <span className="text-blue-600 text-4xl">{formatDisplay(centiseconds)}</span>
            </div>
            <p className="text-gray-500 text-sm">
              {isRunning ? "Running" : time > 0 ? "Paused" : "Ready"}
            </p>
          </div>

          <div className="flex justify-center gap-4">
            {!isRunning ? (
              <button
                onClick={handleStart}
                className="px-8 py-4 bg-green-600 hover:bg-green-700 text-white font-semibold rounded-xl transition-all flex items-center gap-2"
              >
                <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
                  <path d="M8 5v14l11-7z" />
                </svg>
                Start
              </button>
            ) : (
              <button
                onClick={handlePause}
                className="px-8 py-4 bg-yellow-600 hover:bg-yellow-700 text-white font-semibold rounded-xl transition-all flex items-center gap-2"
              >
                <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
                  <path d="M6 19h4V5H6v14zm8-14v14h4V5h-4z" />
                </svg>
                Pause
              </button>
            )}

            <button
              onClick={handleLap}
              disabled={!isRunning}
              className="px-8 py-4 bg-blue-600 hover:bg-blue-700 text-white font-semibold rounded-xl transition-all disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2"
            >
              <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
              Lap
            </button>

            <button
              onClick={handleReset}
              className="px-8 py-4 bg-gray-600 hover:bg-gray-700 text-white font-semibold rounded-xl transition-all flex items-center gap-2"
            >
              <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
              </svg>
              Reset
            </button>
          </div>
        </div>

        {laps.length > 0 && (
          <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl overflow-hidden">
            <div className="p-4 bg-gray-100 dark:bg-gray-700 border-b border-gray-200 dark:border-gray-600">
              <h2 className="font-semibold">Lap Times</h2>
            </div>
            <div className="max-h-64 overflow-y-auto">
              <table className="w-full">
                <thead className="bg-gray-50 dark:bg-gray-900">
                  <tr>
                    <th className="px-4 py-3 text-left text-sm font-medium">Lap</th>
                    <th className="px-4 py-3 text-right text-sm font-medium">Time</th>
                    <th className="px-4 py-3 text-right text-sm font-medium">Split</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                  {laps.map((lap) => (
                    <tr key={lap.id}>
                      <td className="px-4 py-3 text-sm">#{lap.id}</td>
                      <td className="px-4 py-3 text-sm text-right font-mono">
                        {formatDisplay(Math.floor(lap.time / 3600000))}:
                        {formatDisplay(Math.floor((lap.time % 3600000) / 60000))}:
                        {formatDisplay(Math.floor((lap.time % 60000) / 1000))}.
                        {formatDisplay(Math.floor((lap.time % 1000) / 10))}
                      </td>
                      <td className="px-4 py-3 text-sm text-right font-mono text-gray-500">
                        +{formatDisplay(Math.floor(lap.lapTime / 60000))}:
                        {formatDisplay(Math.floor((lap.lapTime % 60000) / 1000))}.
                        {formatDisplay(Math.floor((lap.lapTime % 1000) / 10))}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </div>
    </main>
  );
}
