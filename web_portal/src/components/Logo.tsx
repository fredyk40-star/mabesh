import Image from "next/image";

// logo.png is cropped to its artwork (520 x 682).
export function Logo({ height = 96 }: { height?: number }) {
  return (
    <Image
      src="/logo.png"
      alt="Gentil Ministry & Prayer Camp"
      width={Math.round((height * 520) / 682)}
      height={height}
      priority
    />
  );
}
