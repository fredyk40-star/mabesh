import Image from "next/image";

export function Logo({ height = 96 }: { height?: number }) {
  return (
    <Image
      src="/logo.png"
      alt="Gentil Ministry & Prayer Camp"
      width={Math.round((height * 1024) / 1536)}
      height={height}
      priority
    />
  );
}
