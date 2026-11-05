import { AppHeader } from "@/shared/components/app-header";

export default function MainLayout({ children }: LayoutProps<"/">) {
  return (
    <>
      <AppHeader />
      {children}
    </>
  );
}
