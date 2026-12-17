import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const proposalSchema = {
  type: "object",
  additionalProperties: false,
  required: ["summary", "changes"],
  properties: {
    summary: { type: "string" },
    changes: {
      type: "array",
      items: {
        type: "object",
        additionalProperties: false,
        required: ["task_id", "scheduled_start", "scheduled_end", "reason"],
        properties: {
          task_id: { type: "string" },
          scheduled_start: { type: "string" },
          scheduled_end: { type: "string" },
          reason: { type: "string" },
        },
      },
    },
  },
};

type ProposalChange = {
  task_id: string;
  scheduled_start: string;
  scheduled_end: string;
  reason: string;
};

type Proposal = { summary: string; changes: ProposalChange[] };

function isProposal(value: unknown): value is Proposal {
  if (!value || typeof value !== "object") return false;
  const candidate = value as Record<string, unknown>;
  return typeof candidate.summary === "string" &&
    Array.isArray(candidate.changes) &&
    candidate.changes.every((change) => {
      if (!change || typeof change !== "object") return false;
      const item = change as Record<string, unknown>;
      return typeof item.task_id === "string" &&
        typeof item.scheduled_start === "string" &&
        typeof item.scheduled_end === "string" &&
        typeof item.reason === "string";
    });
}

function overlaps(start: number, end: number, otherStart: number, otherEnd: number) {
  return start < otherEnd && otherStart < end;
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

async function requestGemini(url: string, init: RequestInit): Promise<Response | null> {
  const maxAttempts = 3;
  for (let attempt = 0; attempt < maxAttempts; attempt++) {
    let response: Response;
    try {
      response = await fetch(url, init);
    } catch (error) {
      console.error("Gemini request failed before receiving a response", error);
      if (attempt === maxAttempts - 1) return null;
      await new Promise((resolve) => setTimeout(resolve, 500 * 2 ** attempt));
      continue;
    }

    const shouldRetry = response.status === 408 || response.status === 429 ||
      response.status >= 500;
    if (!shouldRetry || attempt === maxAttempts - 1) return response;

    const retryAfter = Number(response.headers.get("retry-after"));
    const delay = Number.isFinite(retryAfter) && retryAfter > 0
      ? Math.min(retryAfter * 1000, 5000)
      : 500 * 2 ** attempt;
    await response.body?.cancel();
    await new Promise((resolve) => setTimeout(resolve, delay));
  }
  return null;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const authorization = request.headers.get("Authorization");
  if (!authorization) return json({ error: "Sign in to use the planner." }, 401);

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  const geminiKey = Deno.env.get("GEMINI_API_KEY");
  if (!supabaseUrl || !supabaseAnonKey || !geminiKey) {
    return json({ error: "The planning service has not been configured." }, 500);
  }

  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authorization } },
  });
  const { data: authData, error: authError } = await supabase.auth.getUser();
  if (authError || !authData.user) return json({ error: "Your session has expired." }, 401);

  const payload = await request.json().catch(() => null);
  const userRequest = typeof payload?.request === "string" ? payload.request.trim() : "";
  const date = typeof payload?.date === "string" ? payload.date : "";
  if (!userRequest || userRequest.length > 2000 || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    return json({ error: "Provide a planning request and a valid date." }, 400);
  }

  const userId = authData.user.id;
  const [profileResult, taskResult, checkinResult] = await Promise.all([
    supabase.from("profiles").select("timezone, preferred_wake_time, preferred_sleep_time").eq("id", userId).single(),
    supabase.from("tasks").select("id, title, notes, category, priority, energy_required, estimated_minutes, scheduled_start, scheduled_end, status").eq("user_id", userId).neq("status", "completed"),
    supabase.from("wellness_checkins").select("mood_tag, mood_level, energy_level, sleep_hours").eq("user_id", userId).eq("checkin_date", date).maybeSingle(),
  ]);
  if (profileResult.error || taskResult.error || checkinResult.error) {
    return json({ error: "Could not load planning data." }, 500);
  }

  const { data: session, error: sessionError } = await supabase
    .from("ai_sessions")
    .insert({ user_id: userId, title: `Plan for ${date}` })
    .select("id")
    .single();
  if (sessionError || !session) return json({ error: "Could not create a planning session." }, 500);

  const { error: userMessageError } = await supabase.from("ai_messages").insert({
    session_id: session.id,
    user_id: userId,
    role: "user",
    content: userRequest,
  });
  if (userMessageError) return json({ error: "Could not save the planning request." }, 500);

  const planningContext = {
    date,
    profile: profileResult.data,
    wellness: checkinResult.data,
    tasks: taskResult.data,
    user_request: userRequest,
  };
  const geminiModel = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.8-flash";
  const geminiResponse = await requestGemini(
    `https://generativelanguage.googleapis.com/v1beta/models/${geminiModel}:generateContent`,
    {
      method: "POST",
      headers: {
        "x-goog-api-key": geminiKey,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        systemInstruction: {
          parts: [{
            text: "You are Matcha, a considerate scheduling assistant. Return only a schedule proposal for the supplied tasks. Use only task IDs from the context. Respect existing scheduled blocks and the preferred wake and sleep times. Keep the plan gentle when wellness energy is low. Do not schedule completed work. Dates must be ISO 8601 timestamps with an offset. Never make changes outside the requested date.",
          }],
        },
        contents: [{
          role: "user",
          parts: [{ text: JSON.stringify(planningContext) }],
        }],
        generationConfig: {
          responseMimeType: "application/json",
          responseJsonSchema: proposalSchema,
        },
      }),
    },
  );
  if (!geminiResponse || !geminiResponse.ok) {
    const status = geminiResponse?.status;
    console.error(
      "Gemini request failed",
      status ?? "network error",
      geminiResponse ? await geminiResponse.text() : "",
    );
    return json(
      {
        error: "The AI planner is temporarily unavailable. Please try again shortly.",
        code: "ai_provider_unavailable",
        provider_status: status ?? null,
      },
      status === 429 || (status != null && status >= 500) ? 503 : 502,
    );
  }

  const geminiPayload = await geminiResponse.json();
  const rawProposal = geminiPayload.candidates?.[0]?.content?.parts?.[0]?.text;
  if (typeof rawProposal !== "string") return json({ error: "The AI planner returned an invalid response." }, 502);

  let parsedProposal: unknown;
  try {
    parsedProposal = JSON.parse(rawProposal);
  } catch (_) {
    return json({ error: "The AI planner returned invalid schedule data." }, 502);
  }
  if (!isProposal(parsedProposal)) {
    return json({ error: "The AI planner returned invalid schedule data." }, 502);
  }
  const proposal = parsedProposal;

  const taskIds = new Set(taskResult.data.map((task) => task.id));
  const proposedTaskIds = new Set(proposal.changes.map((change) => change.task_id));
  const isValid = proposal.changes.every((change) =>
    taskIds.has(change.task_id) &&
    change.scheduled_start.startsWith(`${date}T`) &&
    change.scheduled_end.startsWith(`${date}T`) &&
    !Number.isNaN(Date.parse(change.scheduled_start)) &&
    !Number.isNaN(Date.parse(change.scheduled_end)) &&
    Date.parse(change.scheduled_end) > Date.parse(change.scheduled_start),
  );
  if (!isValid) return json({ error: "The AI planner proposed invalid task changes." }, 502);

  const occupiedSlots = taskResult.data
    .filter((task) => !proposedTaskIds.has(task.id) && task.scheduled_start && task.scheduled_end)
    .map((task) => ({ start: Date.parse(task.scheduled_start), end: Date.parse(task.scheduled_end) }));
  const proposedSlots = proposal.changes.map((change) => ({
    start: Date.parse(change.scheduled_start),
    end: Date.parse(change.scheduled_end),
  }));
  const hasConflict = proposedSlots.some((slot, index) =>
    occupiedSlots.some((occupied) => overlaps(slot.start, slot.end, occupied.start, occupied.end)) ||
    proposedSlots.some((other, otherIndex) =>
      index !== otherIndex && overlaps(slot.start, slot.end, other.start, other.end)
    )
  );
  if (hasConflict) return json({ error: "The AI planner created overlapping time blocks." }, 502);

  const { data: assistantMessage, error: messageError } = await supabase
    .from("ai_messages")
    .insert({
      session_id: session.id,
      user_id: userId,
      role: "assistant",
      content: proposal.summary,
      proposed_schedule: proposal,
    })
    .select("id")
    .single();
  if (messageError || !assistantMessage) return json({ error: "Could not save the plan." }, 500);

  return json({ ...proposal, message_id: assistantMessage.id });
});
