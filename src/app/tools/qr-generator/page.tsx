"use client";

import { useState, useEffect } from "react";

export default function QRGeneratorPage() {
  const [text, setText] = useState("https://example.com");
  const [qrCodeUrl, setQrCodeUrl] = useState("");
  const [size, setSize] = useState(300);
  const [fgColor, setFgColor] = useState("000000");
  const [bgColor, setBgColor] = useState("ffffff");
  const [isLoading, setIsLoading] = useState(false);

  const generateQR = () => {
    if (!text.trim()) return;
    setIsLoading(true);
    
    const encodedText = encodeURIComponent(text);
    const url = `https://api.qrserver.com/v1/create-qr-code/?size=${size}x${size}&data=${encodedText}&bgcolor=${bgColor}&color=${fgColor}&format=png`;
    
    setQrCodeUrl(url);
    setTimeout(() => setIsLoading(false), 500);
  };

  useEffect(() => {
    generateQR();
  }, []);

  const downloadQR = async () => {
    if (!qrCodeUrl) return;
    
    try {
      const response = await fetch(qrCodeUrl);
      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = "qrcode.png";
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      window.URL.revokeObjectURL(url);
    } catch (error) {
      console.error("Download failed:", error);
    }
  };

  const copyToClipboard = async () => {
    if (!qrCodeUrl) return;
    try {
      await navigator.clipboard.writeText(text);
      alert("Text copied!");
    } catch {
      console.error("Copy failed");
    }
  };

  const presets = [
    { label: "Website", value: "https://example.com" },
    { label: "WiFi", value: "WIFI:S:MyNetwork;T:WPA;P:password;;" },
    { label: "Email", value: "mailto:example@email.com" },
    { label: "Phone", value: "tel:+1234567890" },
    { label: "Bitcoin", value: "bitcoin:1BvBMSEYstWetqTFn5Au4m4GFg7xJaNVN2" },
  ];

  return (
    <main className="min-h-[calc(100vh-4rem)] py-12">
      <div className="max-w-4xl mx-auto px-4">
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold mb-2">📱 QR Code Generator</h1>
          <p className="text-gray-600 dark:text-gray-400">Generate QR codes for any text or URL</p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6">
            <h2 className="font-semibold mb-4">Enter Content</h2>
            
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium mb-2">Text or URL</label>
                <textarea
                  value={text}
                  onChange={(e) => setText(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === "Enter" && !e.shiftKey) {
                      e.preventDefault();
                      generateQR();
                    }
                  }}
                  className="w-full px-4 py-3 rounded-xl bg-gray-100 dark:bg-gray-700 border-0 focus:ring-2 focus:ring-blue-500 resize-none"
                  rows={3}
                  placeholder="Enter text or URL..."
                />
              </div>

              <div className="flex flex-wrap gap-2">
                {presets.map((preset) => (
                  <button
                    key={preset.label}
                    onClick={() => {
                      setText(preset.value);
                      setTimeout(generateQR, 100);
                    }}
                    className="px-3 py-1 text-sm bg-blue-100 dark:bg-blue-900/50 text-blue-700 dark:text-blue-300 rounded-full hover:bg-blue-200 dark:hover:bg-blue-900 transition-colors"
                  >
                    {preset.label}
                  </button>
                ))}
              </div>

              <div>
                <label className="block text-sm font-medium mb-2">Size: {size}x{size}</label>
                <input
                  type="range"
                  min="100"
                  max="500"
                  step="50"
                  value={size}
                  onChange={(e) => setSize(parseInt(e.target.value))}
                  className="w-full h-2 bg-gray-200 rounded-lg appearance-none cursor-pointer"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Foreground Color</label>
                  <div className="flex items-center gap-2">
                    <input
                      type="color"
                      value={`#${fgColor}`}
                      onChange={(e) => setFgColor(e.target.value.slice(1))}
                      className="w-10 h-10 rounded cursor-pointer"
                    />
                    <span className="text-sm font-mono">#{fgColor}</span>
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Background Color</label>
                  <div className="flex items-center gap-2">
                    <input
                      type="color"
                      value={`#${bgColor}`}
                      onChange={(e) => setBgColor(e.target.value.slice(1))}
                      className="w-10 h-10 rounded cursor-pointer"
                    />
                    <span className="text-sm font-mono">#{bgColor}</span>
                  </div>
                </div>
              </div>

              <button
                onClick={generateQR}
                className="w-full py-3 bg-blue-600 hover:bg-blue-700 text-white font-semibold rounded-xl transition-all"
              >
                Generate QR Code
              </button>
            </div>
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-3xl shadow-xl p-6">
            <h2 className="font-semibold mb-4">QR Code Preview</h2>
            
            <div className="flex flex-col items-center">
              <div className="bg-white rounded-2xl p-4 shadow-inner mb-6">
                {isLoading ? (
                  <div className="w-[300px] h-[300px] flex items-center justify-center">
                    <div className="animate-spin rounded-full h-12 w-12 border-4 border-blue-600 border-t-transparent" />
                  </div>
                ) : (
                  <img
                    src={qrCodeUrl}
                    alt="QR Code"
                    className="w-[300px] h-[300px]"
                  />
                )}
              </div>

              <div className="flex gap-4">
                <button
                  onClick={downloadQR}
                  disabled={!qrCodeUrl || isLoading}
                  className="px-6 py-3 bg-green-600 hover:bg-green-700 text-white font-semibold rounded-xl transition-all disabled:opacity-50 flex items-center gap-2"
                >
                  💾 Download
                </button>
                <button
                  onClick={copyToClipboard}
                  className="px-6 py-3 bg-gray-600 hover:bg-gray-700 text-white font-semibold rounded-xl transition-all flex items-center gap-2"
                >
                  📋 Copy Text
                </button>
              </div>
            </div>
          </div>
        </div>

        <div className="mt-8 text-center">
          <div className="inline-block p-4 bg-gray-100 dark:bg-gray-800 rounded-xl">
            <p className="text-sm text-gray-600 dark:text-gray-400">
              💡 QR codes are generated using a free public API. For production use, consider hosting your own QR generation service.
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
