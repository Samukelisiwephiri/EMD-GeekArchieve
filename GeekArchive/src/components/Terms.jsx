"use client";

import React, { useState } from "react";
import { FileText } from "lucide-react";
import Modal from "./Modal";

/** Bump this when the terms change: everyone is asked to agree again. */
export const TERMS_VERSION = "2026-11-29";

/** GitHub-style usernames: letters, numbers and single hyphens, 3–39 characters. */
export function usernameProblem(value) {
  const name = (value || "").trim();
  if (!name) return "Choose a username.";
  if (name.length < 3 || name.length > 39) return "Your username must be 3 to 39 characters long.";
  if (!/^[a-z0-9](?:[a-z0-9]|-(?=[a-z0-9]))*$/i.test(name)) {
    return "Use only letters, numbers and single hyphens in your username (no spaces, and no hyphen at the start or end).";
  }
  return "";
}

/** The Geek Archive terms and conditions. */
export function TermsText() {
  const h = "mt-4 text-sm font-bold text-[#163126]";
  const p = "mt-1 text-sm leading-relaxed text-[#3B2314]";
  return (
    <div>
      <p className="text-xs text-[#8A786D]">Version {TERMS_VERSION}</p>
      <h3 className={h}>1. Subscription fee</h3>
      <p className={p}>
        Project owners agree to pay Geek Archive&apos;s 5% subscription fee. If a project owner fails to pay the 5%
        subscription, Geek Archive will ban the account and may take ownership of the submitted project and
        application to compensate for the 5% that was not paid.
      </p>
      <h3 className={h}>2. Only submit projects you own</h3>
      <p className={p}>
        You may only submit projects that you own or have the right to share. Submitting a project you do not own can
        lead to your account being deleted and banned.
      </p>
      <h3 className={h}>3. Negotiations and agreements</h3>
      <p className={p}>
        Geek Archive will not be held liable for any negotiation processes or agreements that take place between
        project owners and businesses or NGOs.
      </p>
      <h3 className={h}>4. Projects that are not fully built</h3>
      <p className={p}>
        If, after payment, a business receives an application that is not fully built, Geek Archive will not be held
        liable for that. Businesses should check a project&apos;s progress, demo and details before paying.
      </p>
      <h3 className={h}>5. Correct information for businesses and NGOs</h3>
      <p className={p}>
        Businesses and NGOs must sign up using correct information. Failure to do so can lead to the business being
        banned.
      </p>
      <h3 className={h}>6. Agreeing to these terms</h3>
      <p className={p}>
        You must agree to these terms to use Geek Archive. If you do not agree, you cannot access the app.
      </p>
    </div>
  );
}

/** Shown right after sign-up (and to anyone who hasn't agreed yet). No agreement, no access. */
export function TermsGate({ open, userName, onAgree, onDecline }) {
  const [choice, setChoice] = useState("");
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");

  const choose = async (value) => {
    if (saving) return;
    setChoice(value);
    setError("");
    if (value === "decline") {
      onDecline();
      return;
    }
    setSaving(true);
    try {
      await onAgree();
    } catch (err) {
      setError(err?.message || "Couldn't save your answer. Please try again.");
      setChoice("");
    } finally {
      setSaving(false);
    }
  };

  const box = (value, label, selectedClass) => (
    <button
      type="button"
      role="checkbox"
      aria-checked={choice === value}
      disabled={saving}
      onClick={() => choose(value)}
      className={`flex w-full items-center gap-3 rounded-xl border-2 px-4 py-3 text-left text-sm font-semibold transition disabled:opacity-60 ${
        choice === value ? selectedClass : "border-[#D8CFC4] bg-white text-[#2C1A10] hover:bg-[#FAF8F5]"
      }`}
    >
      <span
        aria-hidden="true"
        className={`flex h-5 w-5 shrink-0 items-center justify-center rounded border-2 text-xs ${
          choice === value ? "border-current bg-current" : "border-[#B9AC9F] bg-white"
        }`}
      >
        {choice === value && <span className="text-white">✓</span>}
      </span>
      {label}
    </button>
  );

  return (
    <Modal open={open} onClose={onDecline} dismissible={false} title="Terms and conditions" subtitle={userName ? `Welcome, ${userName}` : undefined} size="md">
      <p className="flex items-center gap-1.5 text-sm text-[#3B2314]">
        <FileText className="h-4 w-4 text-[#5E7A5E]" />
        Please read the Geek Archive terms and conditions before you continue.
      </p>
      <div className="mt-3 max-h-72 overflow-y-auto rounded-xl border border-[#E6DFD5] bg-[#FAF8F5] p-4">
        <TermsText />
      </div>
      <div className="mt-4 space-y-2">
        {box("agree", saving ? "Saving…" : "I agree to the terms and conditions", "border-[#5E7A5E] bg-[#F4F9EC] text-[#163126]")}
        {box("decline", "I do not agree with the terms and conditions", "border-[#A33A2A] bg-[#FDF6F4] text-[#8A2C1E]")}
      </div>
      {error && (
        <p role="alert" className="mt-3 rounded-lg border border-[#E7C3BC] bg-[#FBEDEA] px-3 py-2 text-xs text-[#8A2C1E]">{error}</p>
      )}
      <p className="mt-3 text-[11px] text-[#6E5A4F]">If you do not agree, you will be signed out and cannot use Geek Archive.</p>
    </Modal>
  );
}
