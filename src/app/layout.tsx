import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";
import Navbar from "@/components/Navbar";
import AdBanner from "@/components/AdBanner";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "VisualTools - Beautiful Utility Tools",
  description: "A collection of beautiful, visual utility tools for everyday use",
  keywords: ["utility tools", "world clock", "countdown", "stopwatch", "unit converter", "password generator", "QR code generator"],
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className={`${inter.className} min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 dark:from-gray-900 dark:to-gray-800`}>
        <Navbar />
        {children}
        <AdBanner className="py-8" />
      </body>
    </html>
  );
}
