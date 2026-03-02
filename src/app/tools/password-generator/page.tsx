"use client";

import { useState, useEffect, useCallback } from "react";

export default function PasswordGeneratorPage() {
  const [length, setLength] = useState(16);
  const [includeUppercase, setIncludeUppercase] = useState(true);
  const [includeLowercase, setIncludeLowercase] = useState(true);
  const [includeNumbers, setIncludeNumbers] = useState(true);
  const [includeSymbols, setIncludeSymbols] = useState(true);
  const [excludeAmbiguous, setExcludeAmbiguous] = useState(false);
  const [password, setPassword] = useState("");
  const [copied, setCopied] = useState(false);
  const [history, setHistory] = useState<string[]>([]);
  const [strength, setStrength] = useState<{ label: string; color: string; width: string }>({
    label: "Weak",
    color: "bg-red-500",
    width: "25%",
  });

  const uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  const lowercase = "abcdefghijklmnopqrstuvwxyz";
  const numbers = "0123456789";
  const symbols = "!@#$%^&*()_+-=[]{}|;:,.<>?";
  const ambiguous = "O0Il1";

  const generatePassword = useCallback(() => {
    let chars = "";
    if (includeUppercase) chars += uppercase;
    if (includeLowercase) chars += lowercase;
    if (includeNumbers) chars += numbers;
    if (includeSymbols) chars += symbols;

    if (excludeAmbiguous) {
      chars = chars
        .split("")
        .filter((c) => !ambiguous.includes(c))
        .join("");
    }

    if (chars.length === 0) {
      setPassword("Select at least one option");
      return;
    }

    let result = "";
    for (let i = 0; i < length; i++) {
      result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    setPassword(result);
    setCopied(false);
  }, [length, includeUppercase, includeLowercase, includeNumbers, includeSymbols, excludeAmbiguous]);

  const calculateStrength = useCallback((pwd: string) => {
    if (!pwd || pwd === "Select at least one option") {
      setStrength({ label: "Weak", color: "bg-red-500", width: "25%" });
      return;
    }

    let score = 0;
    if (pwd.length >= 8) score++;
    if (pwd.length >= 12) score++;
    if (pwd.length >= 16) score++;
    if (/[a-z]/.test(pwd)) score++;
    if (/[A-Z]/.test(pwd)) score++;
    if (/[0-9]/.test(pwd)) score++;
    if (/[^a-zA-Z0-9]/.test(pwd)) score++;

    if (score <= 2) {
      setStrength({ label: "Weak", color: "bg-red-500", width: "25%" });
    } else if (score <= 4) {
      setStrength({ label: "Fair", color: "bg-yellow-500", width: "50%" });
    } else if (score <= 6) {
      setStrength({ label: "Good", color: "bg-blue-500", width: "75%" });
    } else {
      setStrength({ label: "Strong", color: "bg-green-500", width: "100%" });
    }
  }, []);

  useEffect(() => {
    generatePassword();
  }, [generatePassword]);

  useEffect(() => {
    calculateStrength(password);
  }, [password, calculateStrength]);

  const copyToClipboard = async () => {
    if (password && password !== "Select at least one option") {
      await navigator.clipboard.writeText(password);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
      
      if (!history.includes(password)) {
        setHistory((prev) => [password, ...prev.slice(0, 4)]);
      }
    }
  };

  const copyFromHistory = async (pwd: string) => {
    await navigator.clipboard.writeText(pwd);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">🔐 Password Generator</h1>
          <p className="text-gray-600 dark:text-gray-400">Generate secure, random passwords</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6 mb-8">
          <div className="flex flex-col md:flex-row gap-4 mb-6">
            <div className="flex-1">
              <div className="bg-gray-100 dark:bg-gray-700 rounded-xl p-4 font-mono text-xl break-all min-h-[60px]">
                {password}
              </div>
            </div>
            <div className="flex gap-2">
              <button
                onClick={generatePassword}
                className="px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white font-semibold rounded-xl transition-all"
              >
                🔄
              </button>
              <button
                onClick={copyToClipboard}
                className="px-6 py-3 bg-green-600 hover:bg-green-700 text-white font-semibold rounded-xl transition-all"
              >
                {copied ? "✓" : "📋"}
              </button>
            </div>
          </div>

          <div className="mb-6">
            <div className="flex justify-between mb-2">
              <label className="text-sm font-medium">Password Length</label>
              <span className="text-sm font-mono">{length}</span>
            </div>
            <input
              type="range"
              min="4"
              max="64"
              value={length}
              onChange={(e) => setLength(parseInt(e.target.value))}
              className="w-full h-2 bg-gray-200 rounded-lg appearance-none cursor-pointer"
            />
            <div className="flex justify-between text-xs text-gray-500 mt-1">
              <span>4</span>
              <span>64</span>
            </div>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={includeUppercase}
                onChange={(e) => setIncludeUppercase(e.target.checked)}
                className="w-5 h-5 rounded text-blue-600"
              />
              <span className="text-sm">ABC Uppercase</span>
            </label>
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={includeLowercase}
                onChange={(e) => setIncludeLowercase(e.target.checked)}
                className="w-5 h-5 rounded text-blue-600"
              />
              <span className="text-sm">abc Lowercase</span>
            </label>
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={includeNumbers}
                onChange={(e) => setIncludeNumbers(e.target.checked)}
                className="w-5 h-5 rounded text-blue-600"
              />
              <span className="text-sm">123 Numbers</span>
            </label>
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={includeSymbols}
                onChange={(e) => setIncludeSymbols(e.target.checked)}
                className="w-5 h-5 rounded text-blue-600"
              />
              <span className="text-sm">#$& Symbols</span>
            </label>
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={excludeAmbiguous}
                onChange={(e) => setExcludeAmbiguous(e.target.checked)}
                className="w-5 h-5 rounded text-blue-600"
              />
              <span className="text-sm">No ambiguous</span>
            </label>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-2xl shadow-lg p-4 mb-8">
          <div className="flex items-center gap-3 mb-2">
            <span className="text-sm font-medium">Password Strength</span>
            <span className="text-sm font-medium text-gray-500">{strength.label}</span>
          </div>
          <div className="h-3 bg-gray-200 rounded-full overflow-hidden">
            <div
              className={`h-full ${strength.color} transition-all duration-300`}
              style={{ width: strength.width }}
            />
          </div>
        </div>

        {history.length > 0 && (
          <div className="bg-white dark:bg-gray-800 rounded-2xl shadow-lg p-6">
            <h3 className="font-semibold mb-4">Recent Passwords</h3>
            <div className="space-y-2">
              {history.map((pwd, index) => (
                <div
                  key={index}
                  className="flex items-center justify-between bg-gray-100 dark:bg-gray-700 rounded-lg px-4 py-2"
                >
                  <code className="font-mono text-sm break-all">{pwd}</code>
                  <button
                    onClick={() => copyFromHistory(pwd)}
                    className="ml-2 px-3 py-1 text-sm bg-gray-200 dark:bg-gray-600 rounded hover:bg-gray-300 dark:hover:bg-gray-500"
                  >
                    📋
                  </button>
                </div>
              ))}
            </div>
          </div>
        )}

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-green-50 dark:bg-green-900/20 rounded-xl">
            <p className="text-sm text-green-800 dark:text-green-200">
              🔒 Passwords are generated locally in your browser. Nothing is sent to any server.
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
