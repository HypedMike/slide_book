import { Suspense } from "react";
import { AiLogView } from "@/features/ai-log";

export default function AiLogPage() {
  return (
    <Suspense>
      <AiLogView />
    </Suspense>
  );
}
