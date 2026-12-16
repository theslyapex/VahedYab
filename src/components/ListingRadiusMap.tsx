"use client";

import { useEffect, useRef, useState } from "react";
import type { Map as LeafletMap, Marker as LeafletMarker, Circle as LeafletCircle } from "leaflet";
import { Crosshair, LocateFixed, MapPin, RotateCcw } from "lucide-react";
import "leaflet/dist/leaflet.css";

type Props = {
  onChange: (center: { latitude: number; longitude: number; radiusKm: number } | null) => void;
};

const MIN_RADIUS = 1;
const MAX_RADIUS = 50;

export default function ListingRadiusMap({ onChange }: Props) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<LeafletMap | null>(null);
  const markerRef = useRef<LeafletMarker | null>(null);
  const circleRef = useRef<LeafletCircle | null>(null);
  const centerRef = useRef<{ latitude: number; longitude: number } | null>(null);
  const onChangeRef = useRef(onChange);
  const [radiusKm, setRadiusKm] = useState(5);
  const radiusRef = useRef(radiusKm);
  const [selected, setSelected] = useState(false);
  const [locating, setLocating] = useState(false);
  onChangeRef.current = onChange;
  radiusRef.current = radiusKm;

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
      const setCenter = (lat: number, lng: number, zoom = 13) => {
        centerRef.current = { latitude: lat, longitude: lng };
        if (!markerRef.current) {
          markerRef.current = L.marker([lat, lng], { icon, draggable: true }).addTo(map);
          markerRef.current.on("drag", () => {
            const point = markerRef.current?.getLatLng();
            if (point) {
              centerRef.current = { latitude: point.lat, longitude: point.lng };
              circleRef.current?.setLatLng(point);
            }
          });
          markerRef.current.on("dragend", () => emitCurrent());
        } else markerRef.current.setLatLng([lat, lng]);
        if (!circleRef.current) {
          circleRef.current = L.circle([lat, lng], {
            radius: radiusRef.current * 1000,
            color: "#78a84c",
            weight: 2,
            opacity: .95,
            fillColor: "#a9d77b",
            fillOpacity: .2,
          }).addTo(map);
        } else circleRef.current.setLatLng([lat, lng]);
        map.setView([lat, lng], Math.max(map.getZoom(), zoom), { animate: true });
        setSelected(true);
        onChangeRef.current({ latitude: lat, longitude: lng, radiusKm: radiusRef.current });
      };
      const emitCurrent = () => {
        const center = centerRef.current;
        if (center) onChangeRef.current({ ...center, radiusKm: radiusRef.current });
      };
      clickHandler = (event) => setCenter(event.latlng.lat, event.latlng.lng);
      map.on("click", clickHandler);
      mapRef.current = map;
    });
    return () => {
      cancelled = true;
      if (mapRef.current) {
        if (clickHandler) mapRef.current.off("click", clickHandler);
        mapRef.current.remove();
        mapRef.current = null;
        markerRef.current = null;
        circleRef.current = null;
      }
    };
  }, []);

  useEffect(() => {
    if (circleRef.current) circleRef.current.setRadius(radiusKm * 1000);
    if (centerRef.current) onChangeRef.current({ ...centerRef.current, radiusKm });
  }, [radiusKm]);

  function clearSelection() {
    if (mapRef.current) {
      if (markerRef.current) mapRef.current.removeLayer(markerRef.current);
      if (circleRef.current) mapRef.current.removeLayer(circleRef.current);
    }
    markerRef.current = null;
    circleRef.current = null;
    centerRef.current = null;
    setSelected(false);
    onChangeRef.current(null);
  }

  function locateMe() {
    if (!navigator.geolocation) return;
    setLocating(true);
    navigator.geolocation.getCurrentPosition(
      (position) => {
        const lat = position.coords.latitude;
        const lng = position.coords.longitude;
        const map = mapRef.current;
        if (!map) return;
        void import("leaflet").then((L) => {
          if (!mapRef.current) return;
          const icon = L.divIcon({
            className: "vahedyab-map-marker",
            html: '<span class="vahedyab-map-marker-pulse"></span><span class="vahedyab-map-marker-pin">●</span>',
            iconSize: [34, 42],
            iconAnchor: [17, 38],
          });
          centerRef.current = { latitude: lat, longitude: lng };
          if (!markerRef.current) {
            markerRef.current = L.marker([lat, lng], { icon, draggable: true }).addTo(map);
            markerRef.current.on("drag", () => {
              const point = markerRef.current?.getLatLng();
              if (point) {
                centerRef.current = { latitude: point.lat, longitude: point.lng };
                circleRef.current?.setLatLng(point);
              }
            });
            markerRef.current.on("dragend", () => onChangeRef.current(centerRef.current ? { ...centerRef.current, radiusKm: radiusRef.current } : null));
          } else markerRef.current.setLatLng([lat, lng]);
          if (!circleRef.current) {
            circleRef.current = L.circle([lat, lng], { radius: radiusKm * 1000, color: "#78a84c", weight: 2, fillColor: "#a9d77b", fillOpacity: .2 }).addTo(map);
          } else circleRef.current.setLatLng([lat, lng]);
          map.setView([lat, lng], 14, { animate: true });
          setSelected(true);
          onChangeRef.current({ latitude: lat, longitude: lng, radiusKm });
        });
        setLocating(false);
      },
      () => setLocating(false),
      { enableHighAccuracy: true, timeout: 10000 }
    );
  }

  return (
    <section className="radius-search-panel">
      <div className="radius-search-heading">
        <div>
          <strong><Crosshair size={17} /> جست‌وجو در محدوده نقشه</strong>
          <p>روی نقشه نقطه‌ای انتخاب کن یا موقعیت فعلی‌ات را بگیر. آگهی‌های داخل دایره نمایش داده می‌شوند.</p>
        </div>
        <div className="radius-search-actions">
          <button type="button" className="radius-map-action" onClick={locateMe} disabled={locating}>
            <LocateFixed size={14} /> {locating ? "در حال دریافت..." : "موقعیت من"}
          </button>
          {selected && <button type="button" className="radius-map-reset" onClick={clearSelection} aria-label="پاک کردن محدوده"><RotateCcw size={14}/></button>}
        </div>
      </div>
      <div className="radius-search-controls">
        <label htmlFor="listing-radius">شعاع جست‌وجو</label>
        <strong>{radiusKm.toLocaleString("fa-IR")} کیلومتر</strong>
        <input id="listing-radius" type="range" min={MIN_RADIUS} max={MAX_RADIUS} step={1} value={radiusKm} onChange={(event) => setRadiusKm(Number(event.target.value))} />
        <div className="radius-range-labels"><span>۱ کیلومتر</span><span>۵۰ کیلومتر</span></div>
      </div>
      <div ref={containerRef} className="radius-search-map" />
      <div className="radius-search-footer">
        {selected ? <span className="radius-selected"><MapPin size={13}/> محدوده انتخاب شد، نتایج داخل دایره فیلتر می‌شوند.</span> : <span>برای تعیین مرکز جست‌وجو، روی نقشه ضربه بزن.</span>}
        <span>شعاع قابل تنظیم از ۱ تا ۵۰ کیلومتر</span>
      </div>
    </section>
  );
}
