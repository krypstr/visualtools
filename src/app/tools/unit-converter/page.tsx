"use client";

import { useState, useEffect } from "react";

type Category = "length" | "weight" | "temperature" | "volume" | "area" | "speed" | "time" | "digital";

interface Unit {
  id: string;
  name: string;
  symbol: string;
  toBase: (val: number) => number;
  fromBase: (val: number) => number;
}

const units: Record<Category, Unit[]> = {
  length: [
    { id: "meter", name: "Meter", symbol: "m", toBase: (v) => v, fromBase: (v) => v },
    { id: "kilometer", name: "Kilometer", symbol: "km", toBase: (v) => v * 1000, fromBase: (v) => v / 1000 },
    { id: "centimeter", name: "Centimeter", symbol: "cm", toBase: (v) => v / 100, fromBase: (v) => v * 100 },
    { id: "millimeter", name: "Millimeter", symbol: "mm", toBase: (v) => v / 1000, fromBase: (v) => v * 1000 },
    { id: "mile", name: "Mile", symbol: "mi", toBase: (v) => v * 1609.344, fromBase: (v) => v / 1609.344 },
    { id: "yard", name: "Yard", symbol: "yd", toBase: (v) => v * 0.9144, fromBase: (v) => v / 0.9144 },
    { id: "foot", name: "Foot", symbol: "ft", toBase: (v) => v * 0.3048, fromBase: (v) => v / 0.3048 },
    { id: "inch", name: "Inch", symbol: "in", toBase: (v) => v * 0.0254, fromBase: (v) => v / 0.0254 },
  ],
  weight: [
    { id: "kilogram", name: "Kilogram", symbol: "kg", toBase: (v) => v, fromBase: (v) => v },
    { id: "gram", name: "Gram", symbol: "g", toBase: (v) => v / 1000, fromBase: (v) => v * 1000 },
    { id: "milligram", name: "Milligram", symbol: "mg", toBase: (v) => v / 1000000, fromBase: (v) => v * 1000000 },
    { id: "pound", name: "Pound", symbol: "lb", toBase: (v) => v * 0.453592, fromBase: (v) => v / 0.453592 },
    { id: "ounce", name: "Ounce", symbol: "oz", toBase: (v) => v * 0.0283495, fromBase: (v) => v / 0.0283495 },
    { id: "ton", name: "Metric Ton", symbol: "t", toBase: (v) => v * 1000, fromBase: (v) => v / 1000 },
  ],
  temperature: [
    { id: "celsius", name: "Celsius", symbol: "°C", toBase: (v) => v, fromBase: (v) => v },
    { id: "fahrenheit", name: "Fahrenheit", symbol: "°F", toBase: (v) => (v - 32) * 5/9, fromBase: (v) => v * 9/5 + 32 },
    { id: "kelvin", name: "Kelvin", symbol: "K", toBase: (v) => v - 273.15, fromBase: (v) => v + 273.15 },
  ],
  volume: [
    { id: "liter", name: "Liter", symbol: "L", toBase: (v) => v, fromBase: (v) => v },
    { id: "milliliter", name: "Milliliter", symbol: "mL", toBase: (v) => v / 1000, fromBase: (v) => v * 1000 },
    { id: "gallon", name: "US Gallon", symbol: "gal", toBase: (v) => v * 3.78541, fromBase: (v) => v / 3.78541 },
    { id: "quart", name: "US Quart", symbol: "qt", toBase: (v) => v * 0.946353, fromBase: (v) => v / 0.946353 },
    { id: "pint", name: "US Pint", symbol: "pt", toBase: (v) => v * 0.473176, fromBase: (v) => v / 0.473176 },
    { id: "cup", name: "US Cup", symbol: "cup", toBase: (v) => v * 0.236588, fromBase: (v) => v / 0.236588 },
    { id: "fluidounce", name: "US Fluid Ounce", symbol: "fl oz", toBase: (v) => v * 0.0295735, fromBase: (v) => v / 0.0295735 },
  ],
  area: [
    { id: "sqmeter", name: "Square Meter", symbol: "m²", toBase: (v) => v, fromBase: (v) => v },
    { id: "sqkilometer", name: "Square Kilometer", symbol: "km²", toBase: (v) => v * 1000000, fromBase: (v) => v / 1000000 },
    { id: "sqfoot", name: "Square Foot", symbol: "ft²", toBase: (v) => v * 0.092903, fromBase: (v) => v / 0.092903 },
    { id: "sqinch", name: "Square Inch", symbol: "in²", toBase: (v) => v * 0.00064516, fromBase: (v) => v / 0.00064516 },
    { id: "sqmile", name: "Square Mile", symbol: "mi²", toBase: (v) => v * 2589988.11, fromBase: (v) => v / 2589988.11 },
    { id: "acre", name: "Acre", symbol: "ac", toBase: (v) => v * 4046.86, fromBase: (v) => v / 4046.86 },
    { id: "hectare", name: "Hectare", symbol: "ha", toBase: (v) => v * 10000, fromBase: (v) => v / 10000 },
  ],
  speed: [
    { id: "mps", name: "Meters per second", symbol: "m/s", toBase: (v) => v, fromBase: (v) => v },
    { id: "kmh", name: "Kilometers per hour", symbol: "km/h", toBase: (v) => v / 3.6, fromBase: (v) => v * 3.6 },
    { id: "mph", name: "Miles per hour", symbol: "mph", toBase: (v) => v * 0.44704, fromBase: (v) => v / 0.44704 },
    { id: "knot", name: "Knot", symbol: "kn", toBase: (v) => v * 0.514444, fromBase: (v) => v / 0.514444 },
    { id: "fps", name: "Feet per second", symbol: "ft/s", toBase: (v) => v * 0.3048, fromBase: (v) => v / 0.3048 },
  ],
  time: [
    { id: "second", name: "Second", symbol: "s", toBase: (v) => v, fromBase: (v) => v },
    { id: "minute", name: "Minute", symbol: "min", toBase: (v) => v * 60, fromBase: (v) => v / 60 },
    { id: "hour", name: "Hour", symbol: "h", toBase: (v) => v * 3600, fromBase: (v) => v / 3600 },
    { id: "day", name: "Day", symbol: "d", toBase: (v) => v * 86400, fromBase: (v) => v / 86400 },
    { id: "week", name: "Week", symbol: "wk", toBase: (v) => v * 604800, fromBase: (v) => v / 604800 },
    { id: "month", name: "Month (30 days)", symbol: "mo", toBase: (v) => v * 2592000, fromBase: (v) => v / 2592000 },
    { id: "year", name: "Year (365 days)", symbol: "yr", toBase: (v) => v * 31536000, fromBase: (v) => v / 31536000 },
  ],
  digital: [
    { id: "byte", name: "Byte", symbol: "B", toBase: (v) => v, fromBase: (v) => v },
    { id: "kilobyte", name: "Kilobyte", symbol: "KB", toBase: (v) => v * 1024, fromBase: (v) => v / 1024 },
    { id: "megabyte", name: "Megabyte", symbol: "MB", toBase: (v) => v * 1024 ** 2, fromBase: (v) => v / 1024 ** 2 },
    { id: "gigabyte", name: "Gigabyte", symbol: "GB", toBase: (v) => v * 1024 ** 3, fromBase: (v) => v / 1024 ** 3 },
    { id: "terabyte", name: "Terabyte", symbol: "TB", toBase: (v) => v * 1024 ** 4, fromBase: (v) => v / 1024 ** 4 },
    { id: "bit", name: "Bit", symbol: "b", toBase: (v) => v / 8, fromBase: (v) => v * 8 },
    { id: "kilobit", name: "Kilobit", symbol: "Kb", toBase: (v) => v * 128, fromBase: (v) => v / 128 },
    { id: "megabit", name: "Megabit", symbol: "Mb", toBase: (v) => v * 131072, fromBase: (v) => v / 131072 },
  ],
};

const categories: { id: Category; name: string; icon: string }[] = [
  { id: "length", name: "Length", icon: "📏" },
  { id: "weight", name: "Weight", icon: "⚖️" },
  { id: "temperature", name: "Temperature", icon: "🌡️" },
  { id: "volume", name: "Volume", icon: "🧪" },
  { id: "area", name: "Area", icon: "📐" },
  { id: "speed", name: "Speed", icon: "🚀" },
  { id: "time", name: "Time", icon: "⏰" },
  { id: "digital", name: "Digital Storage", icon: "💾" },
];

export default function UnitConverterPage() {
  const [category, setCategory] = useState<Category>("length");
  const [fromUnit, setFromUnit] = useState<string>(units.length[0].id);
  const [toUnit, setToUnit] = useState<string>(units.length[1].id);
  const [value, setValue] = useState("1");
  const [result, setResult] = useState("");

  const currentUnits = units[category];

  useEffect(() => {
    setFromUnit(currentUnits[0].id);
    setToUnit(currentUnits[1].id);
    setValue("1");
    setResult("");
  }, [category]);

  const convert = () => {
    const numValue = parseFloat(value);
    if (isNaN(numValue)) {
      setResult("");
      return;
    }
    const from = currentUnits.find((u) => u.id === fromUnit);
    const to = currentUnits.find((u) => u.id === toUnit);
    if (!from || !to) return;
    const baseValue = from.toBase(numValue);
    const finalValue = to.fromBase(baseValue);
    setResult(finalValue.toLocaleString(undefined, { maximumFractionDigits: 6 }));
  };

  const handleCategoryChange = (newCategory: Category) => {
    setCategory(newCategory);
    setFromUnit(units[newCategory][0].id);
    setToUnit(units[newCategory][1].id);
    setValue("1");
    setResult("");
  };

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">📐 Unit Converter</h1>
          <p className="text-gray-600 dark:text-gray-400">Convert between different units</p>
        </div>

        <div className="flex flex-wrap gap-2 justify-center mb-8">
          {categories.map((cat) => (
            <button
              key={cat.id}
              onClick={() => handleCategoryChange(cat.id)}
              className={`px-4 py-2 rounded-full font-medium transition-all ${
                category === cat.id
                  ? "bg-blue-600 text-white"
                  : "bg-white dark:bg-gray-800 text-gray-600 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700"
              }`}
            >
              <span className="mr-1">{cat.icon}</span>
              {cat.name}
            </button>
          ))}
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-medium mb-2">From</label>
              <input
                type="number"
                value={value}
                onChange={(e) => {
                  setValue(e.target.value);
                  const numValue = parseFloat(e.target.value);
                  const from = currentUnits.find((u) => u.id === fromUnit);
                  const to = currentUnits.find((u) => u.id === toUnit);
                  if (!from || !to || isNaN(numValue)) {
                    setResult("");
                    return;
                  }
                  const baseValue = from.toBase(numValue);
                  const finalValue = to.fromBase(baseValue);
                  setResult(finalValue.toLocaleString(undefined, { maximumFractionDigits: 6 }));
                }}
                className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500 text-lg font-mono"
              />
              <select
                value={fromUnit}
                onChange={(e) => {
                  setFromUnit(e.target.value);
                  convert();
                }}
                className="w-full mt-3 px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
              >
                {currentUnits.map((unit) => (
                  <option key={unit.id} value={unit.id}>
                    {unit.name} ({unit.symbol})
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-sm font-medium mb-2">To</label>
              <div className="w-full px-4 py-3 rounded-xl bg-blue-50 dark:bg-blue-900/30 text-lg font-mono text-blue-700 dark:text-blue-300">
                {result || "0"}
              </div>
              <select
                value={toUnit}
                onChange={(e) => {
                  setToUnit(e.target.value);
                  convert();
                }}
                className="w-full mt-3 px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500"
              >
                {currentUnits.map((unit) => (
                  <option key={unit.id} value={unit.id}>
                    {unit.name} ({unit.symbol})
                  </option>
                ))}
              </select>
            </div>
          </div>
        </div>

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-gray-100 dark:bg-gray-800 rounded-xl">
            <p className="text-sm text-gray-600 dark:text-gray-400">
              {value || "0"} {currentUnits.find((u) => u.id === fromUnit)?.name} = {result || "0"} {currentUnits.find((u) => u.id === toUnit)?.name}
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
