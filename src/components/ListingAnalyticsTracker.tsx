"use client";
import { useEffect, useRef } from "react";
import { createClient } from "@/lib/supabase/client";

function sessionId(){
  const key="vahedyab_analytics_session";
  try{
    let value=sessionStorage.getItem(key);
    if(!value){value=crypto.randomUUID();sessionStorage.setItem(key,value);}
    return value;
  }catch{
    return crypto.randomUUID();
  }
}
export default function ListingAnalyticsTracker({listingId,eventType}:{listingId:string;eventType:"impression"|"view"}){
  const ref=useRef<HTMLSpanElement>(null);
  useEffect(()=>{
    let sent=false;
    const track=async()=>{
      if(sent)return;sent=true;
      const client=createClient();if(!client)return;
      const {error}=await client.rpc("vahedyab_track_listing_event",{p_listing_id:listingId,p_event_type:eventType,p_session_id:sessionId()});
      if(error)console.warn("Listing analytics event was not recorded",error.message);
    };
    if(eventType==="view"){void track();return;}
    const node=ref.current;if(!node)return;
    if(!("IntersectionObserver" in window)){void track();return;}
    const observer=new IntersectionObserver(entries=>{
      if(entries.some(entry=>entry.isIntersecting&&entry.intersectionRatio>=0.5)){void track();observer.disconnect();}
    },{threshold:[0.5]});
    observer.observe(node);return()=>observer.disconnect();
  },[listingId,eventType]);
  return <span ref={ref} aria-hidden="true" style={{display:"block",width:1,height:1,overflow:"hidden",opacity:0,pointerEvents:"none"}}/>;
}
