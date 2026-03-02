"use client";

import { useState, useEffect } from "react";
import { differenceInDays, addDays, subDays, format } from "date-fns";

type Mode = "difference" | "add" | "subtract";

export default function DateCalculatorPage() {
  const [mode, setMode] = useState<Mode>("difference");
  const [date1, setDate1] = useState<string>(new Date().toISOString().split("T")[0]);
  const [date2, setDate2] = useState<string>(new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split("T")[0]);
  const [daysToAdd, setDaysToAdd] = useState<string>("30");
  const [result, setResult] = useState<{ days: number; months: number; years: number; breakdown: string } | null>(null);
  const [resultDate, setResultDate] = useState<string>("");

  useEffect(() => {
    calculateResult();
  }, [mode, date1, date2, daysToAdd]);

  const calculateResult = () => {
    if (mode === "difference") {
      const d1 = new Date(date1);
      const d2 = new Date(date2);
      const diff = Math.abs(differenceInDays(d2, d1));
      
      const years = Math.floor(diff / 365);
      const months = Math.floor((diff % 365) / 30);
      const days = diff % 30;

      setResult({
        days: diff,
        months,
        years,
        breakdown: `${years} year${years !== 1 ? "s" : ""}, ${months} month${months !== 1 ? "s" : ""}, ${days} day${days !== 1 ? "s" : ""}`,
      });
      setResultDate("");
    } else if (mode === "add") {
      const d = new Date(date1);
      const days = parseInt(daysToAdd) || 0;
      const resultDateObj = addDays(d, days);
      setResultDate(format(resultDateObj, "EEEE, MMMM d, yyyy"));
      setResult(null);
    } else if (mode === "subtract") {
      const d = new Date(date1);
      const days = parseInt(daysToAdd) || 0;
      const resultDateObj = subDays(d, days);
      setResultDate(format(resultDateObj, "EEEE, MMMM d, yyyy"));
      setResult(null);
    }
  };

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">📅 Date Calculator</h1>
          <p className="text-gray-600 dark:text-gray-400">Calculate differences between dates or add/subtract days</p>
        </div>

        <div className="flex flex-wrap gap-2 justify-center mb-8">
          <button
            onClick={() => setMode("difference")}
            className={`px-6 py-3 rounded-full font-medium transition-all ${
              mode === "difference"
                ? "bg-blue-600 text-white"
                : "bg-white dark:bg-gray-800 text-gray-600 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700"
            }`}
          >
            📊 Difference
          </button>
          <button
            onClick={() => setMode("add")}
            className={`px-6 py-3 rounded-full font-medium transition-all ${
              mode === "add"
                ? "bg-blue-600 text-white"
                : "bg-white dark:bg-gray-800 text-gray-600 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700"
            }`}
          >
            ➕ Add Days
          </button>
          <button
            onClick={() => setMode("subtract")}
            className={`px-6 py-3 rounded-full font-medium transition-all ${
              mode === "subtract"
                ? "bg-blue-600 text-white"
                : "bg-white dark:bg-gray-800 text-gray-600 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700"
            }`}
          >
            ➖ Subtract Days
          </button>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6 mb-8">
          {mode === "difference" ? (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className="block text-sm font-medium mb-2">Start Date</label>
                <input
                  type="date"
                  value={date1}
                  onChange={(e) => setDate1(e.target.value)}
                  className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
                />
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">End Date</label>
                <input
                  type="date"
                  value={date2}
                  onChange={(e) => setDate2(e.target.value)}
                  className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
                />
              </div>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className="block text-sm font-medium mb-2">Start Date</label>
                <input
                  type="date"
                  value={date1}
                  onChange={(e) => setDate1(e.target.value)}
                  className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
                />
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Number of Days</label>
                <input
                  type="number"
                  value={daysToAdd}
                  onChange={(e) => setDaysToAdd(e.target.value)}
                  className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500 text-lg font-mono"
                  placeholder="30"
                />
              </div>
            </div>
          )}
        </div>

        {mode === "difference" && result && (
          <div className="bg-gradient-to-br from-blue-50 to-purple-50 dark:from-blue-900/20 dark:to-purple-900/20 rounded-3xl shadow-xl p-8">
            <div className="text-center">
              <p className="text-gray-600 dark:text-gray-400 mb-2">The difference is</p>
              <p className="text-6xl font-bold text-blue-600 mb-4">{result.days}</p>
              <p className="text-xl text-gray-600 dark:text-gray-400">days</p>
              <div className="mt-6 inline-block px-6 py-3 bg-white dark:bg-gray-800 rounded-xl">
                <p className="text-gray-600 dark:text-gray-400">{result.breakdown}</p>
              </div>
            </div>
          </div>
        )}

        {mode !== "difference" && resultDate && (
          <div className="bg-gradient-to-br from-green-50 to-teal-50 dark:from-green-900/20 dark:to-teal-900/20 rounded-3xl shadow-xl p-8">
            <div className="text-center">
              <p className="text-gray-600 dark:text-gray-400 mb-2">
                {mode === "add" ? "After adding" : "Before subtracting"} {daysToAdd} days
              </p>
              <p className="text-3xl font-bold text-green-600">{resultDate}</p>
            </div>
          </div>
        )}

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-gray-100 dark:bg-gray-800 rounded-xl">
            <p className="text-sm text-gray-600 dark:text-gray-400">
              💡 {mode === "difference" 
                ? `From ${format(new Date(date1), "MMM d, yyyy")} to ${format(new Date(date2), "MMM d, yyyy")}`
                : mode === "add"
                ? `Adding ${daysToAdd} days to ${format(new Date(date1), "MMM d, yyyy")}`
                : `Subtracting ${daysToAdd} days from ${format(new Date(date1), "MMM d, yyyy")}`
              }
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
