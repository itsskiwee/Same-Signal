export default function Home() {
  const configured =
    !!process.env.NEXT_PUBLIC_SUPABASE_URL &&
    !!process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;

  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-4 p-8 text-center">
      <h1 className="text-3xl font-semibold tracking-tight">Coming soon</h1>
      <p className="text-zinc-500">
        Supabase: {configured ? "connected" : "not configured yet"}
      </p>
    </main>
  );
}
