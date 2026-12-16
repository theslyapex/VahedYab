"use client";

import { useEffect, useRef } from "react";
import type { Map as LeafletMap, Marker as LeafletMarker } from "leaflet";
import { Crosshair, MapPin } from "lucide-react";
import "leaflet/dist/leaflet.css";

type Props = {
  latitude: string;
  longitude: string;
  onChange: (latitude: string, longitude: string) => void;
};

export default function LocationMapPicker({ latitude, longitude, onChange }: Props) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<LeafletMap | null>(null);
  const markerRef = useRef<LeafletMarker | null>(null);
  const onChangeRef = useRef(onChange);
  onChangeRef.current = onChange;

  useEffect(() => {
    let cancelled = false;
    let clickHandler: ((event: { latlng: { lat: number; lng: number } }) => void) | null = null;

    void import("leaflet").then((L) => {
      if (cancelled || !containerRef.current || mapRef.current) return;
      const map = L.map(containerRef.current, { scrollWheelZoom: false }).setView([32.2, 53.1], 5);
      L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
        maxZoom: 19,
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noreferrer">OpenStreetMap</a>',
      }).addTo(map);

      const icon = L.divIcon({
        className: "vahedyab-map-marker",
        html: '<span class="vahedyab-map-marker-pulse"></span><span class="vahedyab-map-marker-pin">●</span>',
        iconSize: [34, 42],
        iconAnchor: [17, 38],
      });

      const setMarker = (lat: number, lng: number, zoom = 16) => {
        if (!markerRef.current) {
          markerRef.current = L.marker([lat, lng], { icon, draggable: true }).addTo(map);
          markerRef.current.on("dragend", () => {
            const point = markerRef.current?.getLatLng();
            if (point) onChangeRef.current(point.lat.toFixed(7), point.lng.toFixed(7));
          });
        } else {
          markerRef.current.setLatLng([lat, lng]);
        }
        map.setView([lat, lng], Math.max(map.getZoom(), zoom), { animate: true });
        onChangeRef.current(lat.toFixed(7), lng.toFixed(7));
      };

      clickHandler = (event) => setMarker(event.latlng.lat, event.latlng.lng);
      map.on("click", clickHandler);
      mapRef.current = map;

      const initialLat = Number(latitude);
      const initialLng = Number(longitude);
      if (latitude && longitude && Number.isFinite(initialLat) && Number.isFinite(initialLng)) {
        markerRef.current = L.marker([initialLat, initialLng], { icon, draggable: true }).addTo(map);
        markerRef.current.on("dragend", () => {
          const point = markerRef.current?.getLatLng();
          if (point) onChangeRef.current(point.lat.toFixed(7), point.lng.toFixed(7));
        });
        map.setView([initialLat, initialLng], 16);
      }
    });

    return () => {
      cancelled = true;
      if (mapRef.current) {
        if (clickHandler) mapRef.current.off("click", clickHandler);
        mapRef.current.remove();
        mapRef.current = null;
        markerRef.current = null;
      }
    };
  // The map is initialized once; coordinates are synchronized by the next effect.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map || !latitude || !longitude) return;
    const lat = Number(latitude);
    const lng = Number(longitude);
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) return;
    void import("leaflet").then((L) => {
      if (!mapRef.current) return;
      if (!markerRef.current) {
        const icon = L.divIcon({
          className: "vahedyab-map-marker",
          html: '<span class="vahedyab-map-marker-pulse"></span><span class="vahedyab-map-marker-pin">●</span>',
          iconSize: [34, 42],
          iconAnchor: [17, 38],
        });
        markerRef.current = L.marker([lat, lng], { icon, draggable: true }).addTo(map);
        markerRef.current.on("dragend", () => {
          const point = markerRef.current?.getLatLng();
          if (point) onChangeRef.current(point.lat.toFixed(7), point.lng.toFixed(7));
        });
      } else {
        markerRef.current.setLatLng([lat, lng]);
      }
    });
  }, [latitude, longitude]);

  function locateMe() {
    if (!navigator.geolocation) return;
    navigator.geolocation.getCurrentPosition(
      (position) => {
        const lat = position.coords.latitude;
        const lng = position.coords.longitude;
        const map = mapRef.current;
        if (!map) return;
        void import("leaflet").then((L) => {
          if (!mapRef.current) return;
          if (!markerRef.current) {
            const icon = L.divIcon({
              className: "vahedyab-map-marker",
              html: '<span class="vahedyab-map-marker-pulse"></span><span class="vahedyab-map-marker-pin">●</span>',
              iconSize: [34, 42],
              iconAnchor: [17, 38],
            });
            markerRef.current = L.marker([lat, lng], { icon, draggable: true }).addTo(map);
            markerRef.current.on("dragend", () => {
              const point = markerRef.current?.getLatLng();
              if (point) onChangeRef.current(point.lat.toFixed(7), point.lng.toFixed(7));
            });
          } else {
            markerRef.current.setLatLng([lat, lng]);
          }
          map.setView([lat, lng], 16, { animate: true });
          onChangeRef.current(lat.toFixed(7), lng.toFixed(7));
        });
      },
      () => window.alert("دسترسی به موقعیت مکانی فعال نیست. می‌توانید نقطه ملک را مستقیماً روی نقشه انتخاب کنید."),
      { enableHighAccuracy: true, timeout: 10000 }
    );
  }

  return (
    <section className="location-picker" aria-label="انتخاب موقعیت ملک روی نقشه">
      <div className="location-picker-heading">
        <div>
          <strong><MapPin size={16} /> موقعیت دقیق ملک روی نقشه</strong>
          <p>روی محل ملک بزنید یا نشانگر را بکشید و در نقطه دقیق رها کنید.</p>
        </div>
        <button type="button" className="location-picker-locate" onClick={locateMe}>
          <Crosshair size={15} /> موقعیت من
        </button>
      </div>
      <div ref={containerRef} className="location-picker-map" />
      <div className="location-picker-footer">
        {latitude && longitude
          ? <span className="location-picker-selected">موقعیت انتخاب شد</span>
          : <span>هنوز نقطه‌ای انتخاب نشده است</span>}
        <span dir="ltr">{latitude && longitude ? `${Number(latitude).toFixed(5)} , ${Number(longitude).toFixed(5)}` : "برای انتخاب، روی نقشه کلیک کنید"}</span>
      </div>
    </section>
  );
}
