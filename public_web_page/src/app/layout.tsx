import type { Metadata } from "next";
import { Poppins, Inter } from "next/font/google";
import "./globals.css";

const poppins = Poppins({
  variable: "--font-poppins",
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700", "800"],
});

const inter = Inter({
  variable: "--font-inter",
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700"],
});

export const metadata: Metadata = {
  title: "Parcel Mate - P2P Package Shipping Platform",
  description:
    "Send packages up to 5x cheaper with trusted travelers, or earn money by carrying parcels on your route. Peer-to-peer package shipping across Bangalore, Chennai, Salem, Madurai, Tirunelveli, and Coimbatore.",
  keywords: [
    "parcel mate",
    "p2p delivery",
    "peer to peer logistics",
    "cheaper shipping",
    "delivery app",
    "Quantamloop",
    "Bangalore delivery",
    "Chennai logistics",
    "Tamil Nadu courier",
    "travel and earn",
  ],
  authors: [{ name: "Quantamloop Innovation Private Limited" }],
  creator: "Quantamloop Innovation Private Limited",
  publisher: "Quantamloop Innovation Private Limited",
  openGraph: {
    title: "Parcel Mate - P2P Package Shipping Platform",
    description:
      "Send packages up to 5x cheaper with trusted travelers, or earn money by carrying parcels on your route.",
    type: "website",
    siteName: "Parcel Mate",
    locale: "en_IN",
  },
  twitter: {
    card: "summary_large_image",
    title: "Parcel Mate - P2P Package Shipping Platform",
    description:
      "Send packages up to 5x cheaper with trusted travelers, or earn money by carrying parcels on your route.",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Organization",
    "name": "Parcel Mate",
    "url": "https://parcelmate.in",
    "logo": "https://parcelmate.in/logo.png",
    "description": "P2P package delivery platform connecting senders and travelers.",
    "founder": {
      "@type": "Organization",
      "name": "Quantamloop Innovation Private Limited"
    },
    "areaServed": [
      "Bangalore",
      "Chennai",
      "Salem",
      "Madurai",
      "Tirunelveli",
      "Coimbatore"
    ]
  };

  return (
    <html lang="en" className={`${poppins.variable} ${inter.variable}`}>
      <head>
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
        />
      </head>
      <body>{children}</body>
    </html>
  );
}
