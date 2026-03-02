"use client";

import { useState, useEffect } from "react";
import { format } from "date-fns";
import { toZonedTime } from "date-fns-tz";
import CityCard from "@/components/CityCard";
import CitySearch from "@/components/CitySearch";
import { allCities, City } from "@/lib/cities";

const STORAGE_KEY = "worldspot-cities";

export default function Home() {
  const [selectedCities, setSelectedCities] = useState<City[]>([]);
  const [localTime, setLocalTime] = useState<string>("");
  const [localDate, setLocalDate] = useState<string>("");
  const [isLoaded, setIsLoaded] = useState(false);

  useEffect(() => {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved) {
      try {
        const parsed = JSON.parse(saved);
        setSelectedCities(parsed);
      } catch {
        setSelectedCities(allCities.slice(0, 6));
      }
    } else {
      setSelectedCities(allCities.slice(0, 6));
    }
    setIsLoaded(true);
  }, []);

  useEffect(() => {
    if (!isLoaded) return;

    localStorage.setItem(STORAGE_KEY, JSON.stringify(selectedCities));
  }, [selectedCities, isLoaded]);

  useEffect(() => {
    const updateLocalTime = () => {
      const now = new Date();
      const zonedTime = toZonedTime(now, Intl.DateTimeFormat().resolvedOptions().timeZone);
      setLocalTime(format(zonedTime, "HH:mm:ss"));
      setLocalDate(format(zonedTime, "EEEE, MMMM d, yyyy"));
    };

    updateLocalTime();
    const interval = setInterval(updateLocalTime, 1000);
    return () => clearInterval(interval);
  }, []);

  const handleAddCity = (city: City) => {
    if (!selectedCities.find((c) => c.id === city.id)) {
      setSelectedCities([...selectedCities, city]);
    }
  };

  const handleRemoveCity = (id: string) => {
    setSelectedCities(selectedCities.filter((c) => c.id !== id));
  };

  const selectedIds = selectedCities.map((c) => c.id);

  return (
    <main className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 dark:from-gray-900 dark:to-gray-800">
      <header className="sticky top-0 z-40 bg-white/80 dark:bg-gray-900/80 backdrop-blur-md border-b border-gray-200 dark:border-gray-700">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div>
              <h1 className="text-2xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">
                WorldSpot
              </h1>
              <p className="text-sm text-gray-500 dark:text-gray-400">Beautiful world clock</p>
            </div>
            <div className="text-right">
              <p className="text-2xl font-mono font-bold">{localTime}</p>
              <p className="text-sm text-gray-500 dark:text-gray-400">{localDate}</p>
            </div>
          </div>
        </div>
      </header>

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="mb-8">
          <div className="max-w-md">
            <CitySearch
              cities={allCities}
              onAddCity={handleAddCity}
              selectedCityIds={selectedIds}
            />
          </div>
        </div>

        {selectedCities.length === 0 ? (
          <div className="text-center py-20">
            <div className="text-6xl mb-4">🌍</div>
            <h2 className="text-2xl font-semibold mb-2">No cities added yet</h2>
            <p className="text-gray-500">Search for a city above to get started</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
            {selectedCities.map((city) => (
              <CityCard key={city.id} city={city} onRemove={handleRemoveCity} />
            ))}
          </div>
        )}

        <div className="mt-12 text-center">
          <div className="inline-block p-4 bg-yellow-50 dark:bg-yellow-900/20 rounded-xl">
            <p className="text-sm text-yellow-800 dark:text-yellow-200">
              💡 Tip: Hover over a city card and click the × button to remove it
            </p>
          </div>
        </div>
      </div>

      <footer className="mt-20 py-8 border-t border-gray-200 dark:border-gray-700">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
          <p className="text-gray-500 dark:text-gray-400 text-sm">
            Images from Pexels • Built with ❤️
          </p>
        </div>
      </footer>
    </main>
  );
}
