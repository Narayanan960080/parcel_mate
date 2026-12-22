"use client";

import { useState } from "react";
import Link from "next/link";
import styles from "./page.module.css";

export default function Home() {
  const [openFaq, setOpenFaq] = useState<number | null>(null);

  const toggleFaq = (index: number) => {
    setOpenFaq(openFaq === index ? null : index);
  };

  const cities = [
    { name: "Bangalore", code: "BLR", image: "/images/bangalore.png" },
    { name: "Chennai", code: "MAA", image: "/images/chennai.png" },
    { name: "Salem", code: "SXM", image: "/images/salem.png" },
    { name: "Madurai", code: "IXM", image: "/images/madurai.png" },
    { name: "Tirunelveli", code: "TCR", image: "/images/tirunelveli.png" },
    { name: "Coimbatore", code: "CJB", image: "/images/coimbatore.png" },
  ];

  const faqs = [
    {
      q: "How does P2P package shipping work?",
      a: "It's simple! If you need to send a package, post your request. A traveler heading along that route accepts it, picks it up, and carries it on their trip. Once delivered safely, they get paid, and you save up to 75% on courier costs.",
    },
    {
      q: "Is shipping safe and secured?",
      a: "Yes, security is our top priority. We use OTP (One-Time Password) verifications. The traveler cannot release or complete the trip without the receiver providing the unique Delivery OTP. Senders' payments are held in secure escrow and only disbursed after verified receipt.",
    },
    {
      q: "How are travelers verified?",
      a: "All travelers must complete a government-issued ID verification process (KYC) before being allowed to accept package bookings. This keeps the network trusted and secure.",
    },
    {
      q: "What items are prohibited on Parcel Mate?",
      a: "We strictly prohibit illegal substances, hazardous materials, weapons, currency, and high-value jewelry. Travelers always reserve the right to inspect package contents at handover.",
    },
  ];

  return (
    <div className={styles.wrapper}>
      {/* Header */}
      <header className={styles.header}>
        <div className="container">
          <div className={styles.headerContainer}>
            <Link href="/" className={styles.logo}>
              📦 PARCEL <span className={styles.logoAccent}>MATE</span>
            </Link>
            <nav className={styles.nav}>
              <a href="#how-it-works" className={styles.navLink}>
                How It Works
              </a>
              <a href="#cities" className={styles.navLink}>
                Cities
              </a>
              <a href="#reviews" className={styles.navLink}>
                Reviews
              </a>
              <a href="#faqs" className={styles.navLink}>
                FAQs
              </a>
            </nav>
            <a href="#download" className={styles.ctaButton}>
              Download App
            </a>
          </div>
        </div>
      </header>

      <main>
        {/* Hero Section */}
        <section id="download" className={styles.hero}>
          <div className="container">
            <div className={styles.heroGrid}>
              <div className={`${styles.heroContent} animate-fade-in-up`}>
                <span className={styles.tagline}>PEER-TO-PEER LOGISTICS</span>
                <h1 className={styles.title}>
                  Ship Packages <br />
                  <span className={styles.titleHighlight}>5x Cheaper</span> with Travelers
                </h1>
                <p className={styles.description}>
                  Connect with verified travelers headed your way. Send parcels faster, cheaper, and
                  with direct OTP verification at every checkpoint.
                </p>

                {/* Badges */}
                <div className={styles.badgeGroup}>
                  <a href="https://play.google.com" target="_blank" rel="noopener noreferrer" className={styles.downloadBadge}>
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
                      <path d="M5,3.29A2.89,2.89,0,0,0,4.24,5.43V18.57A2.89,2.89,0,0,0,5,20.71l8.5-8.5Z" />
                      <path d="M17.84,14.62,14.77,12.8,13.5,12.2l-8.5,8.5a2.53,2.53,0,0,0,1.93.09l10.91-6.24A1,1,0,0,0,17.84,14.62Z" />
                      <path d="M17.84,9.38A1,1,0,0,0,17.84,9.38l-10.91-6.2A2.53,2.53,0,0,0,5,3.29L13.5,11.8Z" />
                      <path d="M20,12a1,1,0,0,0-.19-.59l-2-1.15L13.5,12l4.3,2.22,2,1.15A1,1,0,0,0,20,12Z" />
                    </svg>
                    <div className={styles.badgeText}>
                      <span className={styles.badgeLabel}>GET IT ON</span>
                      <span className={styles.badgeVal}>Google Play</span>
                    </div>
                  </a>

                  <a href="https://apple.com" target="_blank" rel="noopener noreferrer" className={styles.downloadBadge}>
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
                      <path d="M18.71,19.5C17.88,20.74,17,21.95,15.66,22a2,2,0,0,1-1.49-.45c-.84-.69-1.84-.69-2.68,0a2,2,0,0,1-1.49.45c-1.34,0-2.28-1.26-3.12-2.47-1.71-2.48-3-7-1.28-10A4.6,4.6,0,0,1,9.45,7.09c1.07,0,2.08.75,2.74.75s1.86-.88,3.15-.75a4.29,4.29,0,0,1,3.46,1.9,4.2,4.2,0,0,0-2.61,3.87,4.3,4.3,0,0,0,1.7,3.4A10,10,0,0,1,18.71,19.5M15.9,4.17a4.26,4.26,0,0,0,1-3.07,4.41,4.41,0,0,0-2.88,1.49,4,4,0,0,0-1,3A3.75,3.75,0,0,0,15.9,4.17Z" />
                    </svg>
                    <div className={styles.badgeText}>
                      <span className={styles.badgeLabel}>Download on the</span>
                      <span className={styles.badgeVal}>App Store</span>
                    </div>
                  </a>
                </div>

                {/* Stats */}
                <div className={styles.statsGrid}>
                  <div>
                    <div className={styles.statVal}>50K+</div>
                    <div className={styles.statLabel}>Deliveries Met</div>
                  </div>
                  <div>
                    <div className={styles.statVal}>6+</div>
                    <div className={styles.statLabel}>Cities Served</div>
                  </div>
                  <div>
                    <div className={styles.statVal}>70%</div>
                    <div className={styles.statLabel}>Avg. Savings</div>
                  </div>
                </div>
              </div>

              <div className={`${styles.heroVisual} animate-fade-in`}>
                <div className={styles.glowBlob}></div>
                <div className={styles.mockupContainer}>
                  <div className={styles.mockupScreen}>
                    <div className={styles.mockupHeader}>
                      <span className={styles.mockupLogo}>📦 ParcelMate</span>
                      <span className={styles.mockupStatus}></span>
                    </div>
                    <div>
                      <div className={styles.mockupCard}>
                        <div style={{ display: "flex", gap: "10px", alignItems: "center" }}>
                          <div className={styles.mockupAvatar}></div>
                          <div>
                            <div style={{ fontWeight: 700, fontSize: "12px" }}>Vijay Kumar</div>
                            <div style={{ fontSize: "10px", color: "var(--text-muted)" }}>★ 4.9 Verified Traveler</div>
                          </div>
                        </div>
                        <div className={styles.mockupPath}>
                          <div><strong>BLR</strong> - Bangalore Hub</div>
                          <div style={{ marginTop: "8px" }}><strong>MAA</strong> - Chennai Central</div>
                        </div>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", fontSize: "11px", marginTop: "10px" }}>
                          <span>Est. Delivery: Today</span>
                          <span style={{ color: "var(--primary)", fontWeight: 700 }}>₹250</span>
                        </div>
                      </div>
                    </div>
                    <div style={{ background: "var(--primary)", color: "#fff", textAlign: "center", padding: "10px", borderRadius: "8px", fontSize: "12px", fontWeight: "bold" }}>
                      Scan Delivery OTP to Release
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* How It Works Section */}
        <section id="how-it-works" className={styles.section}>
          <div className="container">
            <div className={styles.sectionHeader}>
              <h2 className={styles.sectionTitle}>How Parcel Mate Works</h2>
              <p className={styles.sectionSub}>A seamless, safe, and peer-to-peer delivery network built for South India</p>
            </div>
            <div className={`${styles.howItWorksGrid} grid`}>
              <div className={styles.howCard}>
                <div className={styles.iconCircle}>
                  <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <rect x="2" y="7" width="20" height="14" rx="2" ry="2" />
                    <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16" />
                  </svg>
                </div>
                <h3 className={styles.howTitle}>1. Senders Post Parcels</h3>
                <p className={styles.howBody}>
                  Enter your package dimensions, weight, pickup location, and target delivery city.
                </p>
              </div>

              <div className={styles.howCard}>
                <div className={styles.iconCircle}>
                  <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <circle cx="11" cy="11" r="8" />
                    <line x1="21" y1="21" x2="16.65" y2="16.65" />
                  </svg>
                </div>
                <h3 className={styles.howTitle}>2. Instant Match</h3>
                <p className={styles.howBody}>
                  Our matching engine finds verified travelers moving along that exact route on the same day.
                </p>
              </div>

              <div className={styles.howCard}>
                <div className={styles.iconCircle}>
                  <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <rect x="2" y="4" width="20" height="16" rx="2" />
                    <line x1="12" y1="4" x2="12" y2="20" />
                    <line x1="2" y1="12" x2="22" y2="12" />
                  </svg>
                </div>
                <h3 className={styles.howTitle}>3. Secure OTP Delivery</h3>
                <p className={styles.howBody}>
                  The traveler carries the package. Delivery completes instantly upon verifying the receiver's OTP.
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Cities Section */}
        <section id="cities" className={`${styles.section} ${styles.citiesSection}`}>
          <div className="container">
            <div className={styles.sectionHeader}>
              <h2 className={styles.sectionTitle}>Supported Cities</h2>
              <p className={styles.sectionSub}>Offering shipping and transit matches across these major hubs</p>
            </div>
            <div className={`${styles.citiesGrid} grid`}>
              {cities.map((city, index) => (
                <div key={index} className={styles.cityCard}>
                  <img src={city.image} alt={city.name} className={styles.cityCardImage} />
                  <div className={styles.cityCardOverlay}></div>
                  <div className={styles.cityCardContent}>
                    <span className={styles.cityCode}>{city.code}</span>
                    <h3 className={styles.cityName}>{city.name}</h3>
                    <span className={styles.cityAvailable}>Active Corridor</span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Reviews Section */}
        <section id="reviews" className={styles.section}>
          <div className="container">
            <div className={styles.sectionHeader}>
              <h2 className={styles.sectionTitle}>What Our Users Say</h2>
              <p className={styles.sectionSub}>Trusted by thousands of senders and commuters daily</p>
            </div>
            <div className={`${styles.reviewsGrid} grid`}>
              <div className={styles.reviewCard}>
                <div>
                  <div className={styles.stars}>
                    {[...Array(5)].map((_, i) => (
                      <span key={i}>★</span>
                    ))}
                  </div>
                  <p className={styles.reviewBody}>
                    "Sending urgent prototypes from Bangalore to Chennai used to cost a fortune. With
                    Parcel Mate, I match with weekend travelers and get it delivered same-day for ₹200."
                  </p>
                </div>
                <div className={styles.authorInfo}>
                  <div className={styles.avatar}>A</div>
                  <div>
                    <h4 className={styles.authorName}>Ananth R.</h4>
                    <span className={styles.authorRole}>Startup Founder</span>
                  </div>
                </div>
              </div>

              <div className={styles.reviewCard}>
                <div>
                  <div className={styles.stars}>
                    {[...Array(5)].map((_, i) => (
                      <span key={i}>★</span>
                    ))}
                  </div>
                  <p className={styles.reviewBody}>
                    "I commute from Salem to Coimbatore twice a week. Carrying small envelopes/parcels
                    helps me cover my fuel costs completely. The OTP system makes it stress-free."
                  </p>
                </div>
                <div className={styles.authorInfo}>
                  <div className={styles.avatar}>K</div>
                  <div>
                    <h4 className={styles.authorName}>Karthik M.</h4>
                    <span className={styles.authorRole}>Frequent Traveler</span>
                  </div>
                </div>
              </div>

              <div className={styles.reviewCard}>
                <div>
                  <div className={styles.stars}>
                    {[...Array(5)].map((_, i) => (
                      <span key={i}>★</span>
                    ))}
                  </div>
                  <p className={styles.reviewBody}>
                    "Sent homemade sweets from Madurai to my daughter in Tirunelveli. It was delivered
                    safely in just 3 hours by a verified student traveler. Amazing service!"
                  </p>
                </div>
                <div className={styles.authorInfo}>
                  <div className={styles.avatar}>M</div>
                  <div>
                    <h4 className={styles.authorName}>Meenakshi S.</h4>
                    <span className={styles.authorRole}>Home Maker</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* FAQs Section */}
        <section id="faqs" className={`${styles.section} ${styles.faqSection}`}>
          <div className="container">
            <div className={styles.sectionHeader}>
              <h2 className={styles.sectionTitle}>Frequently Asked Questions</h2>
              <p className={styles.sectionSub}>Everything you need to know about peer-to-peer package shipping</p>
            </div>
            <div className={styles.faqList}>
              {faqs.map((faq, index) => (
                <div key={index} className={styles.faqItem}>
                  <button className={styles.faqQuestion} onClick={() => toggleFaq(index)}>
                    <span>{faq.q}</span>
                    <span>{openFaq === index ? "−" : "+"}</span>
                  </button>
                  {openFaq === index && <div className={styles.faqAnswer}>{faq.a}</div>}
                </div>
              ))}
            </div>
          </div>
        </section>
      </main>

      {/* Footer */}
      <footer className={styles.footer}>
        <div className="container">
          <div className={styles.footerGrid}>
            <div className={styles.footerCol}>
              <div className={styles.footerBrand}>📦 Parcel Mate</div>
              <p className={styles.footerDesc}>
                The leading peer-to-peer parcel shipping network. Send items 5x cheaper with verified travelers,
                or cover your journey costs by carrying packages.
              </p>
            </div>
            <div className={styles.footerCol}>
              <h4 className={styles.footerTitle}>Quick Links</h4>
              <ul className={styles.footerLinks}>
                <li>
                  <a href="#how-it-works" className={styles.footerLink}>
                    How It Works
                  </a>
                </li>
                <li>
                  <a href="#cities" className={styles.footerLink}>
                    Supported Cities
                  </a>
                </li>
                <li>
                  <a href="#reviews" className={styles.footerLink}>
                    Client Reviews
                  </a>
                </li>
              </ul>
            </div>
            <div className={styles.footerCol}>
              <h4 className={styles.footerTitle}>Legal</h4>
              <ul className={styles.footerLinks}>
                <li>
                  <Link href="/privacy" className={styles.footerLink}>
                    Privacy Policy
                  </Link>
                </li>
                <li>
                  <Link href="/terms" className={styles.footerLink}>
                    Terms & Conditions
                  </Link>
                </li>
              </ul>
            </div>
          </div>
          <div className={styles.footerBottom}>
            <p>© 2026 Parcel Mate. All rights reserved.</p>
            <p className={styles.devCredit}>
              Developed by Quantamloop Innovation Private Limited
            </p>
          </div>
        </div>
      </footer>
    </div>
  );
}
