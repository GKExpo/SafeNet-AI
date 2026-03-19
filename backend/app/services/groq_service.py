from __future__ import annotations

import textwrap

import httpx

from app.core.config import get_settings


async def _call_groq(system_prompt: str, user_prompt: str) -> str | None:
    settings = get_settings()
    if not settings.groq_api_key:
        return None

    headers = {
        "Authorization": f"Bearer {settings.groq_api_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": settings.groq_model,
        "temperature": 0.3,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
    }
    try:
        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(
                "https://api.groq.com/openai/v1/chat/completions",
                headers=headers,
                json=payload,
            )
            response.raise_for_status()
            data = response.json()
            return data["choices"][0]["message"]["content"].strip()
    except (httpx.HTTPError, KeyError, IndexError):
        return None


async def explain_scan(scan_type: str, summary: str) -> str:
    system = (
        "You are a calm cybersecurity assistant. Explain risk clearly, avoid jargon, "
        "and end with one short protective action."
    )
    user = textwrap.dedent(
        f"""
        Summarize this {scan_type} scan for an everyday mobile user in 2 or 3 short sentences.
        Summary:
        {summary}
        """
    ).strip()
    reply = await _call_groq(system, user)
    return reply or fallback_explanation(scan_type, summary)


async def generate_chat_reply(message: str, context: str | None = None) -> str:
    system = (
        "You are SafeNet AI, a friendly cybersecurity coach. Keep answers concise, "
        "helpful, and actionable. If the user shares a risky scenario, offer safe next steps."
    )
    prompt = message if not context else f"Context:\n{context}\n\nUser:\n{message}"
    reply = await _call_groq(system, prompt)
    if reply:
        return reply
    return (
        "This looks like a good question for a cybersecurity check. Share the suspicious "
        "message, link, or behavior and I will help you assess the risk and suggest next steps."
    )


def fallback_explanation(scan_type: str, summary: str) -> str:
    if scan_type == "link":
        return (
            "This link was reviewed using reputation checks and SafeNet heuristics. "
            f"{summary} Open it only if you trust the sender and the domain."
        )
    return (
        "This message was reviewed for scam patterns, urgency cues, and phishing language. "
        f"{summary} Avoid replying or sharing personal data until it is verified."
    )

