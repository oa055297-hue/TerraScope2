import { useState, useEffect } from 'react'
import { MapContainer, TileLayer, Marker, Popup, useMapEvents } from 'react-leaflet'
import { Button } from '@/components/ui/button.jsx'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card.jsx'
import { Loader2, MapPin, Wind } from 'lucide-react'
import 'leaflet/dist/leaflet.css'
import './App.css'
import './TerraScope.css'

// Fix for default marker icon in react-leaflet
import L from 'leaflet'
import markerIcon2x from 'leaflet/dist/images/marker-icon-2x.png'
import markerIcon from 'leaflet/dist/images/marker-icon.png'
import markerShadow from 'leaflet/dist/images/marker-shadow.png'

delete L.Icon.Default.prototype._getIconUrl
L.Icon.Default.mergeOptions({
  iconUrl: markerIcon,
  iconRetinaUrl: markerIcon2x,
  shadowUrl: markerShadow,
})

// AQI category colors
const AQI_COLORS = {
  'Good': '#00e400',
  'Moderate': '#ffff00',
  'Unhealthy for Sensitive Groups': '#ff7e00',
  'Unhealthy': '#ff0000',
  'Very Unhealthy': '#8f3f97',
  'Hazardous': '#7e0023',
}

function MapClickHandler({ onMapClick }) {
  useMapEvents({
    click: (e) => {
      onMapClick(e.latlng)
    },
  })
  return null
}

function App() {
  const [selectedLocation, setSelectedLocation] = useState(null)
  const [aqiData, setAqiData] = useState(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)

  // Default to Cairo, Egypt
  const defaultCenter = [30.0444, 31.2357]

  const handleMapClick = async (latlng) => {
    setSelectedLocation(latlng)
    setLoading(true)
    setError(null)
    setAqiData(null)

    try {
      const response = await fetch(
        `http://localhost:5000/aqi/current?lat=${latlng.lat}&lon=${latlng.lng}`
      )

      if (!response.ok) {
        const errorData = await response.json()
        throw new Error(errorData.error || 'Failed to fetch AQI data')
      }

      const data = await response.json()
      setAqiData(data)
    } catch (err) {
      setError(err.message)
      console.error('Error fetching AQI data:', err)
    } finally {
      setLoading(false)
    }
  }

  const getAQIColor = (category) => {
    return AQI_COLORS[category] || '#808080'
  }

  return (
    <div className="app-container">
      {/* Header */}
      <header className="header">
        <div className="header-content">
          <div className="logo-section">
            <Wind className="logo-icon" size={32} />
            <h1 className="app-title">TerraScope</h1>
          </div>
          <p className="app-subtitle">Real-time Air Quality Insights from NASA Terra Satellite</p>
        </div>
      </header>

      {/* Main Content */}
      <main className="main-content">
        {/* Map Section */}
        <div className="map-section">
          <MapContainer
            center={defaultCenter}
            zoom={6}
            style={{ height: '100%', width: '100%' }}
            className="map-container"
          >
            <TileLayer
              attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            <MapClickHandler onMapClick={handleMapClick} />
            {selectedLocation && (
              <Marker position={[selectedLocation.lat, selectedLocation.lng]}>
                <Popup>
                  <div className="popup-content">
                    <p className="popup-coords">
                      <MapPin size={14} />
                      {selectedLocation.lat.toFixed(4)}, {selectedLocation.lng.toFixed(4)}
                    </p>
                    {loading && <p className="popup-loading">Loading AQI data...</p>}
                    {error && <p className="popup-error">Error: {error}</p>}
                    {aqiData && (
                      <div className="popup-aqi">
                        <p className="popup-aqi-value">AQI: {aqiData.aqi}</p>
                        <p
                          className="popup-aqi-category"
                          style={{ color: getAQIColor(aqiData.aqi_category) }}
                        >
                          {aqiData.aqi_category}
                        </p>
                      </div>
                    )}
                  </div>
                </Popup>
              </Marker>
            )}
          </MapContainer>
        </div>

        {/* Info Panel */}
        <div className="info-panel">
          <Card className="info-card">
            <CardHeader>
              <CardTitle>Air Quality Information</CardTitle>
              <CardDescription>Click anywhere on the map to get AQI data</CardDescription>
            </CardHeader>
            <CardContent>
              {!selectedLocation && (
                <div className="info-placeholder">
                  <MapPin size={48} className="placeholder-icon" />
                  <p>Select a location on the map to view air quality data</p>
                </div>
              )}

              {loading && (
                <div className="info-loading">
                  <Loader2 className="animate-spin" size={48} />
                  <p>Fetching air quality data...</p>
                </div>
              )}

              {error && (
                <div className="info-error">
                  <p className="error-message">{error}</p>
                  <Button onClick={() => handleMapClick(selectedLocation)} className="retry-button">
                    Retry
                  </Button>
                </div>
              )}

              {aqiData && !loading && (
                <div className="info-data">
                  <div className="aqi-display">
                    <div
                      className="aqi-circle"
                      style={{ backgroundColor: getAQIColor(aqiData.aqi_category) }}
                    >
                      <span className="aqi-value">{aqiData.aqi}</span>
                    </div>
                    <div className="aqi-details">
                      <p className="aqi-category">{aqiData.aqi_category}</p>
                      <p className="aqi-pollutant">Primary Pollutant: {aqiData.pollutant}</p>
                    </div>
                  </div>

                  <div className="data-grid">
                    <div className="data-item">
                      <span className="data-label">Location</span>
                      <span className="data-value">
                        {aqiData.latitude.toFixed(4)}, {aqiData.longitude.toFixed(4)}
                      </span>
                    </div>
                    <div className="data-item">
                      <span className="data-label">AOD Value</span>
                      <span className="data-value">{aqiData.aod_value.toFixed(4)}</span>
                    </div>
                    <div className="data-item">
                      <span className="data-label">PM2.5 (µg/m³)</span>
                      <span className="data-value">{aqiData.pm25_value.toFixed(2)}</span>
                    </div>
                    <div className="data-item">
                      <span className="data-label">MODIS Tile</span>
                      <span className="data-value">{aqiData.modis_tile}</span>
                    </div>
                  </div>

                  <div className="aqi-legend">
                    <h4>AQI Scale</h4>
                    <div className="legend-items">
                      {Object.entries(AQI_COLORS).map(([category, color]) => (
                        <div key={category} className="legend-item">
                          <div className="legend-color" style={{ backgroundColor: color }}></div>
                          <span className="legend-label">{category}</span>
                        </div>
                      ))}
                    </div>
                  </div>
                </div>
              )}
            </CardContent>
          </Card>
        </div>
      </main>

      {/* Footer */}
      <footer className="footer">
        <p>Data Source: NASA Terra MODIS Satellite | Powered by Beta Tech</p>
      </footer>
    </div>
  )
}

export default App
