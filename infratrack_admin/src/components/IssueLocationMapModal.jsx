import { useEffect, useMemo, useRef, useState } from "react";
import {
  CircleMarker,
  MapContainer,
  Popup,
  TileLayer,
  ZoomControl,
} from "react-leaflet";
import { MapPin, X } from "lucide-react";
import { getIssueCoordinates, getIssueMapLayerConfig } from "../mapSearch.js";

export default function IssueLocationMapModal({ issue, address, onClose }) {
  const coordinates = useMemo(
    () => getIssueCoordinates(issue.latitude, issue.longitude),
    [issue.latitude, issue.longitude],
  );
  const [mapLayer, setMapLayer] = useState("street");
  const tileLayer = getIssueMapLayerConfig(mapLayer);
  const closeButtonRef = useRef(null);

  useEffect(() => {
    if (!coordinates) return undefined;

    const previousOverflow = document.body.style.overflow;
    const previousFocus = document.activeElement;
    const handleKeyDown = (event) => {
      if (event.key === "Escape") onClose();
    };

    document.body.style.overflow = "hidden";
    window.addEventListener("keydown", handleKeyDown);
    closeButtonRef.current?.focus();

    return () => {
      document.body.style.overflow = previousOverflow;
      window.removeEventListener("keydown", handleKeyDown);
      if (previousFocus instanceof HTMLElement) previousFocus.focus();
    };
  }, [coordinates, onClose]);

  if (!coordinates) return null;

  return (
    <div
      className="issue-location-map-backdrop"
      onClick={(event) => {
        event.stopPropagation();
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <section
        className="issue-location-map-dialog"
        role="dialog"
        aria-modal="true"
        aria-labelledby="issue-location-map-title"
        onClick={(event) => event.stopPropagation()}
      >
        <header className="issue-location-map-header">
          <div>
            <h2 id="issue-location-map-title">{issue.title}</h2>
            <p className="issue-location-map-address">
              <MapPin size={15} aria-hidden="true" />
              <span>
                {issue.location} · {address}
              </span>
            </p>
            <p className="issue-location-map-coordinates">
              {coordinates[0].toFixed(5)}°, {coordinates[1].toFixed(5)}°
            </p>
          </div>
          <button
            ref={closeButtonRef}
            type="button"
            className="issue-location-map-close"
            onClick={onClose}
            aria-label="Close location map"
          >
            <X size={19} />
          </button>
        </header>
        <div className="issue-location-map-canvas">
          <MapContainer
            center={coordinates}
            zoom={18}
            scrollWheelZoom
            zoomControl={false}
            className="issue-location-map-leaflet"
          >
            <ZoomControl position="topright" />
            <TileLayer {...tileLayer} />
            <CircleMarker
              center={coordinates}
              radius={9}
              pathOptions={{
                color: "#ffffff",
                fillColor: "#c1592b",
                fillOpacity: 0.9,
                weight: 3,
              }}
            >
              <Popup>
                <strong>{issue.title}</strong>
                <br />
                {issue.location}
              </Popup>
            </CircleMarker>
          </MapContainer>
          <div
            className="map-layer-switcher issue-location-map-layer-switcher"
            role="group"
            aria-label="Map layer"
          >
            <button
              type="button"
              className={mapLayer === "street" ? "active" : ""}
              aria-pressed={mapLayer === "street"}
              onClick={() => setMapLayer("street")}
            >
              Street
            </button>
            <button
              type="button"
              className={mapLayer === "satellite" ? "active" : ""}
              aria-pressed={mapLayer === "satellite"}
              onClick={() => setMapLayer("satellite")}
            >
              Satellite
            </button>
          </div>
        </div>
      </section>
    </div>
  );
}
