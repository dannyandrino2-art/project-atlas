import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}','./components/**/*.{ts,tsx}'], theme: { extend: { colors: { ink: '#102A43', atlas: '#116466', mist: '#F5F8F7', coral: '#FF7A59' }, boxShadow: { soft: '0 10px 30px rgba(16,42,67,.08)' } } }, plugins: [] } satisfies Config;
