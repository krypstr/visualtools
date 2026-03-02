"use client";

interface AdBannerProps {
  slot?: string;
  className?: string;
}

export default function AdBanner({ slot, className = "" }: AdBannerProps) {
  return (
    <div className={`flex justify-center py-4 ${className}`}>
      <div className="w-full max-w-[728px] h-[90px] bg-gray-100 dark:bg-gray-800 rounded-lg flex items-center justify-center">
        <span className="text-gray-400 text-sm">
          Advertisement Placeholder
        </span>
      </div>
    </div>
  );
}

export function AdPlaceholder() {
  return (
    <div className="flex justify-center py-2">
      <div className="w-full max-w-[300px] h-[250px] bg-gray-50 dark:bg-gray-900 rounded-lg flex items-center justify-center border border-dashed border-gray-300 dark:border-gray-700">
        <span className="text-gray-400 text-xs">Ad Space</span>
      </div>
    </div>
  );
}
