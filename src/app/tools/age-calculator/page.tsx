"use client";

import { useState, useEffect } from "react";
import { differenceInYears, differenceInMonths, differenceInDays, format, isValid, parse } from "date-fns";

export default function AgeCalculatorPage() {
  const [birthDate, setBirthDate] = useState<string>("1990-01-01");
  const [result, setResult] = useState<{
    years: number;
    months: number;
    days: number;
    totalDays: number;
    nextBirthday: string;
    zodiac: string;
  } | null>(null);

  const zodiacSigns = [
    { name: "Capricorn", symbol: "♑", start: { month: 0, day: 20 }, end: { month: 1, day: 18 } },
    { name: "Aquarius", symbol: "♒", start: { month: 1, day: 19 }, end: { month: 2, day: 20 } },
    { name: "Pisces", symbol: "♓", start: { month: 2, day: 21 }, end: { month: 3, day: 19 } },
    { name: "Aries", symbol: "♈", start: { month: 3, day: 20 }, end: { month: 4, day: 20 } },
    { name: "Taurus", symbol: "♉", start: { month: 4, day: 21 }, end: { month: 5, day: 20 } },
    { name: "Gemini", symbol: "♊", start: { month: 5, day: 21 }, end: { month: 6, day: 22 } },
    { name: "Cancer", symbol: "♋", start: { month: 6, day: 23 }, end: { month: 7, day: 22 } },
    { name: "Leo", symbol: "♌", start: { month: 7, day: 23 }, end: { month: 8, day: 22 } },
    { name: "Virgo", symbol: "♍", start: { month: 8, day: 23 }, end: { month: 9, day: 22 } },
    { name: "Libra", symbol: "♎", start: { month: 9, day: 23 }, end: { month: 10, day: 21 } },
    { name: "Scorpio", symbol: "♏", start: { month: 10, day: 22 }, end: { month: 11, day: 21 } },
    { name: "Sagittarius", symbol: "♐", start: { month: 11, day: 22 }, end: { month: 0, day: 19 } },
  ];

  const getZodiac = (date: Date): { name: string; symbol: string } => {
    const month = date.getMonth();
    const day = date.getDate();
    const sign = zodiacSigns.find(
      (z) => (z.start.month === month && day >= z.start.day) || (z.end.month === month && day <= z.end.day)
    );
    return sign || zodiacSigns[0];
  };

  const calculateAge = () => {
    const birth = new Date(birthDate);
    if (!isValid(birth)) return;

    const today = new Date();
    
    let years = differenceInYears(today, birth);
    let months = differenceInMonths(today, birth) % 12;
    let days = differenceInDays(today, new Date(today.getFullYear(), today.getMonth(), birth.getDate()));
    
    if (days < 0) {
      months--;
      const lastMonth = new Date(today.getFullYear(), today.getMonth(), 0);
      days = differenceInDays(today, new Date(today.getFullYear(), today.getMonth() - 1, birth.getDate()));
    }

    const totalDays = differenceInDays(today, birth);

    let nextBirthday = new Date(today.getFullYear(), birth.getMonth(), birth.getDate());
    if (nextBirthday < today) {
      nextBirthday = new Date(today.getFullYear() + 1, birth.getMonth(), birth.getDate());
    }
    const daysUntilBirthday = differenceInDays(nextBirthday, today);

    const zodiac = getZodiac(birth);

    setResult({
      years,
      months,
      days: Math.abs(days),
      totalDays,
      nextBirthday: daysUntilBirthday === 0 
        ? "Today! 🎂" 
        : `${daysUntilBirthday} days left`,
      zodiac: `${zodiac.symbol} ${zodiac.name}`,
    });
  };

  useEffect(() => {
    calculateAge();
  }, [birthDate]);

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">🎂 Age Calculator</h1>
          <p className="text-gray-600 dark:text-gray-400">Calculate your age in years, months, and days</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6 mb-8">
          <label className="block text-sm font-medium mb-2">Your Birth Date</label>
          <input
            type="date"
            value={birthDate}
            onChange={(e) => setBirthDate(e.target.value)}
            className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500 text-lg"
          />
        </div>

        {result && (
          <div className="space-y-6">
            <div className="bg-gradient-to-br from-purple-50 to-pink-50 dark:from-purple-900/20 dark:to-pink-900/20 rounded-3xl shadow-xl p-8">
              <div className="text-center mb-6">
                <div className="text-6xl mb-4">🎉</div>
                <p className="text-5xl font-bold text-purple-600 mb-2">
                  {result.years} <span className="text-2xl text-gray-500">years</span>
                </p>
                <p className="text-2xl text-gray-600 dark:text-gray-400">
                  {result.months} months, {result.days} days
                </p>
              </div>

              <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                <div className="bg-white dark:bg-gray-800 rounded-xl p-4 text-center">
                  <p className="text-3xl font-bold text-blue-600">{result.years}</p>
                  <p className="text-sm text-gray-500">Years</p>
                </div>
                <div className="bg-white dark:bg-gray-800 rounded-xl p-4 text-center">
                  <p className="text-3xl font-bold text-green-600">{result.months}</p>
                  <p className="text-sm text-gray-500">Months</p>
                </div>
                <div className="bg-white dark:bg-gray-800 rounded-xl p-4 text-center">
                  <p className="text-3xl font-bold text-orange-600">{result.days}</p>
                  <p className="text-sm text-gray-500">Days</p>
                </div>
                <div className="bg-white dark:bg-gray-800 rounded-xl p-4 text-center">
                  <p className="text-3xl font-bold text-purple-600">{result.totalDays.toLocaleString()}</p>
                  <p className="text-sm text-gray-500">Total Days</p>
                </div>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="bg-white dark:bg-gray-800 rounded-2xl shadow-lg p-6">
                <div className="flex items-center gap-3 mb-2">
                  <span className="text-3xl">🎂</span>
                  <h3 className="font-semibold">Next Birthday</h3>
                </div>
                <p className="text-2xl font-bold text-pink-600">{result.nextBirthday}</p>
              </div>

              <div className="bg-white dark:bg-gray-800 rounded-2xl shadow-lg p-6">
                <div className="flex items-center gap-3 mb-2">
                  <span className="text-3xl">{result.zodiac.split(" ")[0]}</span>
                  <h3 className="font-semibold">Zodiac Sign</h3>
                </div>
                <p className="text-2xl font-bold text-indigo-600">{result.zodiac.split(" ")[1]}</p>
              </div>
            </div>
          </div>
        )}

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-gray-100 dark:bg-gray-800 rounded-xl">
            <p className="text-sm text-gray-600 dark:text-gray-400">
              Born on {format(new Date(birthDate), "MMMM d, yyyy")}
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
