'use client';

import { useEffect } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Anchor, Box, Group, Text } from '@mantine/core';
import { IconClock, IconHeart, IconHome2, IconPhoto, IconUserCircle } from '@tabler/icons-react';
import UserMenu from '@/shell/UserMenu';
import { ARCHIVE, serif } from '@/homepage/constants';

const navLinkProps = {
  underline: 'never' as const,
  styles: {
    root: {
      color: '#78716c',
      fontSize: '0.9375rem',
      fontFamily: serif,
      fontWeight: 300,
      transition: 'color 0.2s ease',
      '&:hover': { color: ARCHIVE.primary },
    },
  },
};

const mobileNavItems = [
  { href: '/', label: '首页', icon: IconHome2 },
  { href: '/timeline', label: '时间线', icon: IconClock },
  { href: '/posts', label: '生活记录', icon: IconPhoto },
  { href: '/about', label: '关于我们', icon: IconHeart },
  { href: '/admin', label: '用户', icon: IconUserCircle },
];

function isMobileNavItemActive(href: string, pathname: string) {
  if (href === '/admin') {
    return pathname === '/login' || pathname === '/admin' || pathname.startsWith('/admin/');
  }
  if (href === '/') return pathname === '/';
  return pathname === href || pathname.startsWith(`${href}/`);
}

export default function SiteHeader() {
  const pathname = usePathname() ?? '/';

  useEffect(() => {
    if (!document.documentElement.classList.contains('ios-native-tabs')) return undefined;

    const header = document.querySelector<HTMLElement>('.site-root-header');
    if (!header) return undefined;

    let lastScrollY = Math.max(0, window.scrollY);
    let hiddenPixels = 0;
    let frame = 0;

    const updateHeader = () => {
      frame = 0;
      const scrollY = Math.max(0, window.scrollY);
      const height = header.offsetHeight;
      hiddenPixels = scrollY === 0
        ? 0
        : Math.min(height, Math.max(0, hiddenPixels + scrollY - lastScrollY));
      header.style.transform = `translate3d(0, ${-hiddenPixels}px, 0)`;
      lastScrollY = scrollY;
    };

    const onScroll = () => {
      if (!frame) frame = window.requestAnimationFrame(updateHeader);
    };

    window.addEventListener('scroll', onScroll, { passive: true });
    return () => {
      window.removeEventListener('scroll', onScroll);
      if (frame) window.cancelAnimationFrame(frame);
      header.style.transform = '';
    };
  }, [pathname]);

  return (
    <>
      <Box
        component="header"
        className="site-root-header"
        pos="fixed"
        top={0}
        left={0}
        right={0}
        style={{
          zIndex: 50,
          background: 'rgba(250, 249, 245, 0.88)',
          backdropFilter: 'blur(20px)',
          WebkitBackdropFilter: 'blur(20px)',
          boxShadow: ARCHIVE.navShadow,
        }}
      >
        <Group justify="space-between" align="center" px={{ base: 20, md: 32 }} py={16} maw={1280} mx="auto" wrap="nowrap">
          <Anchor component={Link} href="/" underline="never" aria-label="LoveLetter 首页">
            <Text
              fz="xl"
              fw={400}
              fs="italic"
              style={{ fontFamily: serif, color: ARCHIVE.primary }}
            >
              LoveLetter
            </Text>
          </Anchor>

          <Group gap={32} visibleFrom="md" className="site-desktop-links" wrap="nowrap" align="center">
            <Anchor component={Link} href="/timeline" {...navLinkProps}>
              时间线
            </Anchor>
            <Anchor component={Link} href="/posts" {...navLinkProps}>
              生活记录
            </Anchor>
            <Anchor component={Link} href="/about" {...navLinkProps}>
              关于我们
            </Anchor>
          </Group>

          <Box className="site-header-account">
            <UserMenu />
          </Box>
        </Group>
      </Box>

      <Box component="nav" className="site-tab-nav" aria-label="主导航" hiddenFrom="md">
        <div className="site-tab-nav-inner">
          {mobileNavItems.map(({ href, label, icon: Icon }) => {
            const active = isMobileNavItemActive(href, pathname);
            return (
              <Link
                key={href}
                href={href}
                className={`site-tab-link${active ? ' is-active' : ''}`}
                aria-current={active ? 'page' : undefined}
              >
                <Icon size={22} stroke={active ? 2.2 : 1.7} aria-hidden="true" />
                <span>{label}</span>
              </Link>
            );
          })}
        </div>
      </Box>
    </>
  );
}
