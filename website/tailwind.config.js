/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "index.html",
    "about.html",
    "features.html",
    "faq.html",
    "support.html",
    "privacy.html",
    "terms.html",
    "src/**/*.{js,css}",
  ],
  theme: {
    extend: {
      colors: {
        brand: {
          primary: "#800020",
          wine: "#A83250",
          highlight: "#D58B9B",
          deep: "#4A0010",
        },
        charcoal: {
          900: "#121212",
          800: "#1B1B1D",
          700: "#242426",
          600: "#343235",
        },
        ivory: {
          primary: "#F5F0E8",
          muted: "#A5A1A0",
        },
      },
      fontFamily: {
        display: ["Libre Caslon Display", "Georgia", "Cambria", "serif"],
        sans: ["Inter", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "Roboto", "sans-serif"],
      },
      borderRadius: {
        control: "6px",
        card: "10px",
      },
      boxShadow: {
        "soft": "0 4px 20px -4px rgba(0,0,0,0.35)",
        "book": "0 8px 32px -4px rgba(0,0,0,0.45)",
      },
      animation: {
        "fade-in": "fadeIn 0.8s ease-out forwards",
        "slide-down": "slideDown 0.6s ease-out forwards",
        "rise-up": "riseUp 0.6s ease-out forwards",
        "blur-focus": "blurFocus 1.2s ease-out forwards",
      },
      keyframes: {
        fadeIn: {
          "0%": { opacity: "0" },
          "100%": { opacity: "1" },
        },
        slideDown: {
          "0%": { transform: "translateY(-20px)", opacity: "0" },
          "100%": { transform: "translateY(0)", opacity: "1" },
        },
        riseUp: {
          "0%": { transform: "translateY(40px)", opacity: "0" },
          "100%": { transform: "translateY(0)", opacity: "1" },
        },
        blurFocus: {
          "0%": { filter: "blur(20px)", opacity: "0" },
          "100%": { filter: "blur(0)", opacity: "1" },
        },
      },
    },
  },
  plugins: [],
}
