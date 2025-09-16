/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'standalone',
  
  // Environment variables
  env: {
    ML_GATEWAY_URL: process.env.ML_GATEWAY_URL || 'http://localhost:8080',
    PROMETHEUS_URL: process.env.PROMETHEUS_URL || 'http://localhost:9090',
    GRAFANA_URL: process.env.GRAFANA_URL || 'http://localhost:3001',
  },
  
  // API rewrites for development
  async rewrites() {
    return [
      {
        source: '/api/ml/:path*',
        destination: `${process.env.ML_GATEWAY_URL || 'http://localhost:8080'}/api/v1/:path*`,
      },
      {
        source: '/api/metrics/:path*',
        destination: `${process.env.PROMETHEUS_URL || 'http://localhost:9090'}/api/v1/:path*`,
      },
    ];
  },
  
  // Headers for CORS in development
  async headers() {
    return [
      {
        source: '/(.*)',
        headers: [
          {
            key: 'X-Frame-Options',
            value: 'DENY',
          },
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'Referrer-Policy',
            value: 'origin-when-cross-origin',
          },
        ],
      },
    ];
  },
  
  // Experimental features
  experimental: {
    serverComponentsExternalPackages: ['ws'],
  },
  
  // TypeScript configuration
  typescript: {
    ignoreBuildErrors: false,
  },
  
  // ESLint configuration
  eslint: {
    ignoreDuringBuilds: false,
  },
  
  // Image optimization
  images: {
    domains: ['localhost'],
    unoptimized: process.env.NODE_ENV === 'development',
  },
  
  // Webpack configuration for handling WebSocket
  webpack: (config, { isServer }) => {
    if (!isServer) {
      config.resolve.fallback = {
        ...config.resolve.fallback,
        fs: false,
        net: false,
        tls: false,
      };
    }
    return config;
  },
};

module.exports = nextConfig;