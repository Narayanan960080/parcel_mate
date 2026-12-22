import type { Metadata } from "next";
import Link from "next/link";
import styles from "../legal.module.css";

export const metadata: Metadata = {
  title: "Privacy Policy - Parcel Mate",
  description: "Privacy Policy for Parcel Mate delivery services, developed by Quantamloop Innovation Private Limited.",
};

export default function PrivacyPolicy() {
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
            <h1 className={styles.title}>Privacy Policy</h1>
            <span className={styles.date}>Last Updated: June 25, 2026</span>
            <hr className={styles.divider} />

            <h2 className={styles.sectionTitle}>1. Information We Collect</h2>
            <p className={styles.sectionBody}>
              We collect information to provide better services to all our users. This includes account details (name,
              phone number, profile photo, gender, city), delivery destinations, package descriptions, OTP
              authentication logs, and communication history in chat windows.
            </p>

            <h2 className={styles.sectionTitle}>2. How We Use Information</h2>
            <p className={styles.sectionBody}>
              We use the information collected to facilitate peer-to-peer parcel matching, handle package pick-up and
              delivery verifications securely via OTPs, resolve customer disputes, send notification alerts, and
              verify user identification status through our administrators.
            </p>

            <h2 className={styles.sectionTitle}>3. Information Security</h2>
            <p className={styles.sectionBody}>
              Parcel Mate implements industry-standard data security measures. Communication between your device and our
              servers is secured. Sensitive transactions like OTP codes, package status updates, and user verification
              records are strictly controlled and accessed only by authorized systems.
            </p>

            <h2 className={styles.sectionTitle}>4. Developer Information</h2>
            <p className={styles.sectionBody}>
              This application is developed, operated, and maintained by <strong>Quantamloop Innovation Private
              Limited</strong>. If you have any inquiries regarding data protection or private rights, please contact
              support@quantamloop.com.
            </p>

            <h2 className={styles.sectionTitle}>5. Changes to this Policy</h2>
            <p className={styles.sectionBody}>
              We may update this Privacy Policy from time to time. Significant changes will be announced in-app or posted
              here on our website.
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
