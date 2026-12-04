/// <reference types="jsr:@supabase/functions-js/edge-runtime.d.ts" />
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return json({error:"Method not allowed"},405);
 const url=Deno.env.get("SUPABASE_URL")!,serviceKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
 const admin=createClient(url,serviceKey,{auth:{persistSession:false}});
 try{
  const body=await req.json(),action=body.action;
  if(action==="subscribe"){
   const sub=body.subscription;
   if(!sub?.endpoint||!sub?.keys?.p256dh||!sub?.keys?.auth||!String(sub.endpoint).startsWith("https://"))return json({error:"Invalid subscription"},400);
   const {error}=await admin.from("push_subscriptions").upsert({endpoint:sub.endpoint,subscription:sub,updated_at:new Date().toISOString()});
   if(error)throw error;
   return json({ok:true});
  }
  if(action==="send"){
   const token=(req.headers.get("Authorization")||"").replace(/^Bearer\s+/i,"");
   if(!token)return json({error:"Authentication required"},401);
   const {data:userData,error:userError}=await admin.auth.getUser(token);
   if(userError||!userData.user)return json({error:"Invalid session"},401);
   const {data:membership,error:membershipError}=await admin.from("site_admins").select("user_id").eq("user_id",userData.user.id).maybeSingle();
   if(membershipError||!membership)return json({error:"Administrator access required"},403);
   const pub=Deno.env.get("VAPID_PUBLIC_KEY"),priv=Deno.env.get("VAPID_PRIVATE_KEY"),subject=Deno.env.get("VAPID_SUBJECT");
   if(!pub||!priv||!subject)return json({error:"Push credentials are not configured"},503);
   webpush.setVapidDetails(subject,pub,priv);
   const {data:rows,error}=await admin.from("push_subscriptions").select("endpoint,subscription");
   if(error)throw error;
   const payload=JSON.stringify({title:String(body.title||"AUP School Kunnumkai").slice(0,120),body:String(body.body||"A new school notice is available.").slice(0,240),url:String(body.url||"/#notices")});
   let sent=0,removed=0;
   for(const row of rows||[]){try{await webpush.sendNotification(row.subscription,payload);sent++}catch(e){if(e?.statusCode===404||e?.statusCode===410){await admin.from("push_subscriptions").delete().eq("endpoint",row.endpoint);removed++;}}}
   return json({ok:true,sent,removed});
  }
  return json({error:"Unknown action"},400);
 }catch(error){console.error(error);return json({error:"Push operation failed"},500);}
});
