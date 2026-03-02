import Link from "next/link";

const tools = [
  {
    name: "World Clock",
    description: "Beautiful world clock with stunning city images from around the globe",
    icon: "🌍",
    href: "/tools/world-clock",
    color: "from-blue-500 to-cyan-500",
  },
  {
    name: "Countdown",
    description: "Create stunning countdowns to any event with scenic backgrounds",
    icon: "⏱️",
    href: "/tools/countdown",
    color: "from-purple-500 to-pink-500",
  },
  {
    name: "Stopwatch",
    description: "Precision stopwatch with lap timing and beautiful design",
    icon: "⏲️",
    href: "/tools/stopwatch",
    color: "from-orange-500 to-red-500",
  },
  {
    name: "Time Zone Converter",
    description: "Convert times between different time zones instantly",
    icon: "🕐",
    href: "/tools/timezone",
    color: "from-green-500 to-teal-500",
  },
  {
    name: "Unit Converter",
    description: "Convert between units with visual examples",
    icon: "📐",
    href: "/tools/unit-converter",
    color: "from-indigo-500 to-purple-500",
  },
  {
    name: "Date Calculator",
    description: "Calculate differences between dates, add or subtract days",
    icon: "📅",
    href: "/tools/date-calculator",
    color: "from-pink-500 to-rose-500",
  },
  {
    name: "Age Calculator",
    description: "Calculate age in years, months, and days",
    icon: "🎂",
    href: "/tools/age-calculator",
    color: "from-yellow-500 to-orange-500",
  },
  {
    name: "Password Generator",
    description: "Generate secure, random passwords",
    icon: "🔐",
    href: "/tools/password-generator",
    color: "from-gray-600 to-gray-800",
  },
  {
    name: "QR Code Generator",
    description: "Generate QR codes for any text or URL",
    icon: "📱",
    href: "/tools/qr-generator",
    color: "from-green-400 to-green-600",
  },
];

export default function Home() {
  return (
    <main className="min-h-[calc(100vh-4rem)]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-bold mb-4 bg-gradient-to-r from-blue-600 via-purple-600 to-pink-600 bg-clip-text text-transparent">
            VisualTools
          </h1>
          <p className="text-xl text-gray-600 dark:text-gray-300 max-w-2xl mx-auto">
            Beautiful, visual utility tools designed to make everyday tasks easier
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {tools.map((tool) => (
            <Link
              key={tool.href}
              href={tool.href}
              className="group relative overflow-hidden rounded-2xl bg-white dark:bg-gray-800 shadow-lg hover:shadow-xl transition-all duration-300 hover:-translate-y-1"
            >
              <div className={`absolute inset-0 bg-gradient-to-br ${tool.color} opacity-0 group-hover:opacity-10 transition-opacity`} />
              <div className="p-6">
                <div className="text-4xl mb-4">{tool.icon}</div>
                <h2 className="text-xl font-semibold mb-2">{tool.name}</h2>
                <p className="text-gray-600 dark:text-gray-400 text-sm">{tool.description}</p>
              </div>
              <div className={`absolute bottom-0 left-0 right-0 h-1 bg-gradient-to-r ${tool.color} transform scale-x-0 group-hover:scale-x-100 transition-transform`} />
            </Link>
          ))}
        </div>

        <div className="mt-16 text-center">
          <div className="inline-block p-6 bg-white dark:bg-gray-800 rounded-2xl shadow-lg">
            <p className="text-gray-600 dark:text-gray-400 mb-2">💡 More tools coming soon!</p>
            <p className="text-sm text-gray-500">All tools are free to use • No registration required</p>
          </div>
        </div>
      </div>

      <footer className="py-8 border-t border-gray-200 dark:border-gray-700">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
          <p className="text-gray-500 dark:text-gray-400 text-sm">
            Images from Pexels • Built with ❤️ using Next.js
          </p>
        </div>
      </footer>
    </main>
  );
}
