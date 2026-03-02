"use client";

import { useState } from "react";
import { City } from "@/lib/cities";

interface CitySearchProps {
  cities: City[];
  onAddCity: (city: City) => void;
  selectedCityIds: string[];
}

export default function CitySearch({ cities, onAddCity, selectedCityIds }: CitySearchProps) {
  const [query, setQuery] = useState("");
  const [isOpen, setIsOpen] = useState(false);

  const availableCities = cities.filter((city) => !selectedCityIds.includes(city.id));
  const filtered = query.trim()
    ? availableCities.filter(
        (city) =>
          city.name.toLowerCase().includes(query.toLowerCase()) ||
          city.country.toLowerCase().includes(query.toLowerCase())
      )
    : availableCities.slice(0, 8);

  const handleSelect = (city: City) => {
    onAddCity(city);
    setQuery("");
    setIsOpen(false);
  };

  return (
    <div className="relative">
      <div className="relative">
        <input
          type="text"
          value={query}
          onChange={(e) => {
            setQuery(e.target.value);
            setIsOpen(true);
          }}
          onFocus={() => setIsOpen(true)}
          placeholder="Search for a city..."
          className="w-full px-4 py-3 pl-11 bg-gray-100 dark:bg-gray-800 border-0 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none transition-all"
        />
        <svg
          xmlns="http://www.w3.org/2000/svg"
          className="absolute left-4 top-1/2 -translate-y-1/2 h-5 w-5 text-gray-400"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"
          />
        </svg>
      </div>

      {isOpen && filtered.length > 0 && (
        <div className="absolute top-full left-0 right-0 mt-2 bg-white dark:bg-gray-800 rounded-xl shadow-xl overflow-hidden z-50 max-h-64 overflow-y-auto">
          {filtered.map((city) => (
            <button
              key={city.id}
              onClick={() => handleSelect(city)}
              className="w-full px-4 py-3 flex items-center gap-3 hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors text-left"
            >
              <span className="text-xl">{city.flag}</span>
              <div>
                <p className="font-medium">{city.name}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400">{city.country}</p>
              </div>
            </button>
          ))}
        </div>
      )}

      {isOpen && query && filtered.length === 0 && (
        <div className="absolute top-full left-0 right-0 mt-2 bg-white dark:bg-gray-800 rounded-xl shadow-xl p-4 text-center text-gray-500">
          No cities found
        </div>
      )}
    </div>
  );
}
