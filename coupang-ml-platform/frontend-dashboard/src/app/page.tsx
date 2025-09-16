'use client';

import { useEffect, useState } from 'react';

interface PlatformMetrics {
  totalInferences: number;
  activeModels: number;
  avgLatency: number;
  throughputQPS: number;
  errorRate: number;
  systemHealth: 'healthy' | 'degraded' | 'critical';
}

export default function Dashboard() {
  const [metrics, setMetrics] = useState<PlatformMetrics>({
    totalInferences: 1247293,
    activeModels: 12,
    avgLatency: 47,
    throughputQPS: 2247,
    errorRate: 0.03,
    systemHealth: 'healthy'
  });

  const [lastUpdated, setLastUpdated] = useState<Date>(new Date());
  const [isLoading, setIsLoading] = useState(false);

  useEffect(() => {
    const interval = setInterval(() => {
      // Simulate data updates
      setMetrics({
        totalInferences: Math.floor(Math.random() * 200000) + 1200000,
        activeModels: Math.floor(Math.random() * 5) + 10,
        avgLatency: Math.floor(Math.random() * 25) + 35,
        throughputQPS: Math.floor(Math.random() * 800) + 1800,
        errorRate: Math.random() * 0.1,
        systemHealth: Math.random() > 0.9 ? 'degraded' : 'healthy'
      });
      setLastUpdated(new Date());
    }, 30000);

    return () => clearInterval(interval);
  }, []);

  const refreshData = () => {
    setIsLoading(true);
    setMetrics({
      totalInferences: Math.floor(Math.random() * 200000) + 1200000,
      activeModels: Math.floor(Math.random() * 5) + 10,
      avgLatency: Math.floor(Math.random() * 25) + 35,
      throughputQPS: Math.floor(Math.random() * 800) + 1800,
      errorRate: Math.random() * 0.1,
      systemHealth: Math.random() > 0.9 ? 'degraded' : 'healthy'
    });
    setLastUpdated(new Date());
    setTimeout(() => setIsLoading(false), 1000);
  };

  return (
    <div style={{
      fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
      background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
      minHeight: '100vh',
      color: 'white',
      padding: '2rem'
    }}>
      <div style={{ maxWidth: '1400px', margin: '0 auto' }}>
        {/* Header */}
        <div style={{
          background: 'rgba(255,255,255,0.1)',
          backdropFilter: 'blur(10px)',
          borderRadius: '16px',
          padding: '32px',
          marginBottom: '24px',
          border: '1px solid rgba(255,255,255,0.2)'
        }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap' }}>
            <div>
              <h1 style={{ fontSize: '3rem', fontWeight: 700, marginBottom: '8px', textShadow: '0 2px 4px rgba(0,0,0,0.3)' }}>
                🚀 Coupang ML Platform
              </h1>
              <p style={{ fontSize: '1.2rem', opacity: 0.9 }}>
                Real-time monitoring and management for ML infrastructure
              </p>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '16px', flexWrap: 'wrap' }}>
              <span style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '8px',
                background: 'rgba(34,197,94,0.2)',
                color: '#86efac',
                padding: '8px 16px',
                borderRadius: '25px',
                fontSize: '0.875rem',
                fontWeight: 600,
                border: '1px solid rgba(34,197,94,0.3)'
              }}>
                <span style={{
                  width: '8px',
                  height: '8px',
                  background: '#22c55e',
                  borderRadius: '50%',
                  animation: 'pulse 2s infinite'
                }}></span>
                System {metrics.systemHealth}
              </span>

              <button
                onClick={refreshData}
                disabled={isLoading}
                style={{
                  background: 'rgba(59,130,246,0.8)',
                  color: 'white',
                  border: 'none',
                  padding: '12px 24px',
                  borderRadius: '10px',
                  fontSize: '0.875rem',
                  fontWeight: 600,
                  cursor: isLoading ? 'not-allowed' : 'pointer',
                  opacity: isLoading ? 0.7 : 1,
                  backdropFilter: 'blur(10px)',
                  transition: 'all 0.3s ease'
                }}
              >
                {isLoading ? '🔄 Updating...' : '🔄 Refresh'}
              </button>
            </div>
          </div>
        </div>

        {/* Metrics Grid */}
        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
          gap: '24px',
          marginBottom: '32px'
        }}>
          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)',
            transition: 'transform 0.3s ease'
          }}>
            <div style={{ fontSize: '2.5rem', marginBottom: '12px' }}>🧠</div>
            <div style={{ fontSize: '0.875rem', fontWeight: 500, opacity: 0.8, marginBottom: '8px', textTransform: 'uppercase', letterSpacing: '0.5px' }}>
              Total Inferences
            </div>
            <div style={{ fontSize: '2.5rem', fontWeight: 700, marginBottom: '6px', textShadow: '0 2px 4px rgba(0,0,0,0.3)' }}>
              {metrics.totalInferences.toLocaleString()}
            </div>
            <div style={{ fontSize: '0.875rem', color: '#86efac', fontWeight: 500 }}>
              +15.2% from last hour
            </div>
          </div>

          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2.5rem', marginBottom: '12px' }}>🗃️</div>
            <div style={{ fontSize: '0.875rem', fontWeight: 500, opacity: 0.8, marginBottom: '8px', textTransform: 'uppercase', letterSpacing: '0.5px' }}>
              Active Models
            </div>
            <div style={{ fontSize: '2.5rem', fontWeight: 700, marginBottom: '6px', textShadow: '0 2px 4px rgba(0,0,0,0.3)' }}>
              {metrics.activeModels}
            </div>
            <div style={{ fontSize: '0.875rem', color: '#86efac', fontWeight: 500 }}>
              Search, Ads, Recommendations
            </div>
          </div>

          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2.5rem', marginBottom: '12px' }}>⚡</div>
            <div style={{ fontSize: '0.875rem', fontWeight: 500, opacity: 0.8, marginBottom: '8px', textTransform: 'uppercase', letterSpacing: '0.5px' }}>
              Avg Latency
            </div>
            <div style={{ fontSize: '2.5rem', fontWeight: 700, marginBottom: '6px', textShadow: '0 2px 4px rgba(0,0,0,0.3)' }}>
              {metrics.avgLatency}ms
            </div>
            <div style={{ fontSize: '0.875rem', color: '#86efac', fontWeight: 500 }}>
              -8ms from target (100ms)
            </div>
          </div>

          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2.5rem', marginBottom: '12px' }}>📈</div>
            <div style={{ fontSize: '0.875rem', fontWeight: 500, opacity: 0.8, marginBottom: '8px', textTransform: 'uppercase', letterSpacing: '0.5px' }}>
              Throughput
            </div>
            <div style={{ fontSize: '2.5rem', fontWeight: 700, marginBottom: '6px', textShadow: '0 2px 4px rgba(0,0,0,0.3)' }}>
              {metrics.throughputQPS.toLocaleString()} QPS
            </div>
            <div style={{ fontSize: '0.875rem', color: '#86efac', fontWeight: 500 }}>
              Peak: 3,500 QPS today
            </div>
          </div>
        </div>

        {/* Dashboard Content */}
        <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: '24px' }}>
          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <h2 style={{ fontSize: '1.5rem', fontWeight: 600, marginBottom: '20px', display: 'flex', alignItems: 'center', gap: '12px' }}>
              📊 Performance Overview
            </h2>
            <div style={{
              background: 'rgba(255,255,255,0.05)',
              border: '2px dashed rgba(255,255,255,0.3)',
              borderRadius: '12px',
              height: '320px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: 'rgba(255,255,255,0.7)',
              fontSize: '1.1rem',
              textAlign: 'center'
            }}>
              <div>
                <div style={{ fontSize: '1.5rem', marginBottom: '12px' }}>📈 Real-time Metrics</div>
                Interactive performance charts would be displayed here<br/>
                <em>(Latency trends, throughput analysis, error rates)</em>
              </div>
            </div>
          </div>

          <div style={{
            background: 'rgba(255,255,255,0.1)',
            backdropFilter: 'blur(10px)',
            borderRadius: '16px',
            padding: '28px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <h3 style={{ fontSize: '1.25rem', fontWeight: 600, marginBottom: '20px', display: 'flex', alignItems: 'center', gap: '12px' }}>
              🔧 System Services
            </h3>
            <div>
              {[
                { name: 'ML Gateway', status: '✅ Running' },
                { name: 'PostgreSQL', status: '✅ Healthy' },
                { name: 'Redis Cache', status: '✅ Active' },
                { name: 'Kafka Brokers', status: '✅ Online' },
                { name: 'Triton Server', status: '✅ Ready' },
                { name: 'Prometheus', status: '✅ Collecting' }
              ].map((service, index) => (
                <div key={index} style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '16px 0',
                  borderBottom: index < 5 ? '1px solid rgba(255,255,255,0.1)' : 'none'
                }}>
                  <span style={{ fontWeight: 500 }}>{service.name}</span>
                  <span style={{
                    background: 'rgba(34,197,94,0.2)',
                    color: '#86efac',
                    padding: '6px 12px',
                    borderRadius: '8px',
                    fontSize: '0.75rem',
                    fontWeight: 600,
                    border: '1px solid rgba(34,197,94,0.3)'
                  }}>
                    {service.status}
                  </span>
                </div>
              ))}
            </div>

            <div style={{ marginTop: '24px' }}>
              <h4 style={{ marginBottom: '12px', fontSize: '1.1rem' }}>🔗 Quick Access</h4>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                {[
                  { name: '🌐 ML Gateway API', url: 'http://localhost:32168' },
                  { name: '📈 Grafana Dashboard', url: 'http://localhost:30301' },
                  { name: '💓 Health Check', url: 'http://localhost:32168/actuator/health' },
                  { name: '🤖 Triton Server', url: 'http://localhost:30800' }
                ].map((link, index) => (
                  <a
                    key={index}
                    href={link.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    style={{
                      background: 'rgba(168,85,247,0.2)',
                      color: '#c4b5fd',
                      padding: '8px 16px',
                      borderRadius: '8px',
                      textDecoration: 'none',
                      fontSize: '0.875rem',
                      fontWeight: 500,
                      border: '1px solid rgba(168,85,247,0.3)',
                      transition: 'all 0.3s ease',
                      display: 'block'
                    }}
                  >
                    {link.name}
                  </a>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Footer */}
        <div style={{
          textAlign: 'center',
          marginTop: '32px',
          opacity: 0.7,
          fontSize: '0.875rem'
        }}>
          <p>🎯 Coupang ML Platform v1.0.0 | Last updated: {lastUpdated.toLocaleTimeString()} | Powered by Next.js & React</p>
        </div>
      </div>

      <style jsx>{`
        @keyframes pulse {
          0%, 100% { opacity: 1; }
          50% { opacity: 0.5; }
        }
      `}</style>
    </div>
  );
}