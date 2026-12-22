import type { Metadata } from "next";
import Link from "next/link";
import styles from "../legal.module.css";

export const metadata: Metadata = {
  title: "Terms and Conditions - Parcel Mate",
  description: "Terms and Conditions of service for Parcel Mate delivery platform, developed by Quantamloop Innovation Private Limited.",
};

export default function TermsAndConditions() {
  return (
    <div className={styles.wrapper}>
      {/* Header */}
      <header className={styles.header}>
        <div className="container">
          <div className={styles.headerContainer}>
            <Link href="/" className={styles.logo}>
              📦 PARCEL <span className={styles.logoAccent}>MATE</span>
            </Link>
            <Link href="/" className={styles.homeLink}>
              Home
            </Link>
          </div>
        </div>
      </header>

      {/* Main content */}
      <main className={styles.main}>
        <div className="container">
          <div className={styles.card}>
            <h1 className={styles.title}>Terms & Conditions</h1>
            <span className={styles.date}>Last Updated: June 25, 2026</span>
            <hr className={styles.divider} />

            <h2 className={styles.sectionTitle}>1. Acceptance of Terms</h2>
            <p className={styles.sectionBody}>
              By downloading, accessing, or using the Parcel Mate mobile application or web portal, you agree to comply
              with and be bound by these Terms and Conditions. These terms apply to all senders, travelers, and platform
              visitors.
            </p>

            <h2 className={styles.sectionTitle}>2. Description of Service</h2>
            <p className={styles.sectionBody}>
              Parcel Mate is a peer-to-peer delivery platform. We facilitate connections between Senders who want packages
              carried to a destination and Travelers who have available space during their transit. Senders pay a fee,
              from which the traveler receives earnings and the platform takes a fee.
            </p>

            <h2 className={styles.sectionTitle}>3. Security & Verification</h2>
            <p className={styles.sectionBody}>
              To safeguard deliveries, all pickups and deliveries must be authorized through OTP codes. Handing over a
              package requires the traveler to verify the Pickup OTP, and final package release requires the traveler to
              verify the Delivery OTP. Users must provide valid government-issued ID to be verified for traveler operations.
            </p>

            <h2 className={styles.sectionTitle}>4. Prohibited Packages</h2>
            <p className={styles.sectionBody}>
              Users represent and warrant that they will not ship or carry illegal substances, hazardous materials, weapons,
              currency, or any items prohibited by local laws. Travelers reserve the right to inspect packages before pick-up.
            </p>

            <h2 className={styles.sectionTitle}>5. Limitation of Liability</h2>
            <p className={styles.sectionBody}>
              This platform is developed, maintained, and operated by <strong>Quantamloop Innovation Private Limited</strong>.
              Quantamloop acts solely as a matching service provider and does not inspect packages nor control traveler travel
              details. Quantamloop is not liable for package damages, losses, or delays resulting from peer-to-peer arrangements.
            </p>
          </div>
        </div>
      </main>

      {/* Footer */}
      <footer className={styles.footer}>
        <div className="container">
          <p>© 2026 Developed by Quantamloop Innovation Private Limited. All rights reserved.</p>
        </div>
      </footer>
    </div>
  );
}
