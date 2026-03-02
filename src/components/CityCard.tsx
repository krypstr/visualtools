"use client";

import { useState, useEffect } from "react";
import { format } from "date-fns";
import { toZonedTime } from "date-fns-tz";
import { City } from "@/lib/cities";

interface CityCardProps {
  city: City;
  onRemove: (id: string) => void;
}

export default function CityCard({ city, onRemove }: CityCardProps) {
  const [time, setTime] = useState<string>("");
  const [date, setDate] = useState<string>("");
  const [isDay, setIsDay] = useState<boolean>(true);

  useEffect(() => {
    const updateTime = () => {
      const now = new Date();
      const zonedTime = toZonedTime(now, city.timezone);
      setTime(format(zonedTime, "HH:mm"));
      setDate(format(zonedTime, "EEE, MMM d"));
      
      const hours = zonedTime.getHours();
      setIsDay(hours >= 6 && hours < 18);
    };

    updateTime();
    const interval = setInterval(updateTime, 1000);
    return () => clearInterval(interval);
  }, [city.timezone]);

  return (
    <div className="relative group overflow-hidden rounded-2xl aspect-[4/3] shadow-lg">
      <img
        src={city.imageUrl}
        alt={`${city.name} city`}
        className="absolute inset-0 w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
      />
      <div className={`absolute inset-0 ${isDay ? "bg-gradient-to-t from-black/60 via-black/20 to-transparent" : "bg-gradient-to-t from-black/70 via-black/30 to-transparent"}`} />
      
      <button
        onClick={() => onRemove(city.id)}
        className="absolute top-3 right-3 w-8 h-8 rounded-full bg-black/40 hover:bg-black/60 text-white opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center"
        aria-label="Remove city"
      >
        <svg xmlns="http://www.w3.org/2000/svg" className="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
        </svg>
      </button>

      <div className="absolute bottom-0 left-0 right-0 p-5 text-white">
        <div className="flex items-center gap-2 mb-1">
          <span className="text-2xl">{city.flag}</span>
          <h3 className="text-xl font-semibold">{city.name}</h3>
        </div>
        <p className="text-white/70 text-sm mb-2">{city.country}</p>
        <div className="flex items-end justify-between">
          <div>
            <p className="text-4xl font-bold tracking-wider">{time}</p>
            <p className="text-white/70 text-sm">{date}</p>
          </div>
          <div className={`px-3 py-1 rounded-full text-xs font-medium ${isDay ? "bg-yellow-400/80 text-yellow-900" : "bg-blue-400/80 text-white"}`}>
            {isDay ? "☀️ Day" : "🌙 Night"}
          </div>
        </div>
      </div>
    </div>
  );
}
