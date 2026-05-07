# Wearvo Setup Guide

Quick start guide to get your Wearvo MVP running locally and deployed.

## Prerequisites

- Node.js 18+ installed
- npm or yarn package manager
- A Supabase account (free tier works)
- A Google Cloud account (for OAuth)

## Step 1: Supabase Setup (5 minutes)

### Create Project
1. Go to [supabase.com](https://supabase.com)
2. Click "New Project"
3. Fill in:
   - Project name: `wearvo`
   - Database password: (save this!)
   - Region: Choose closest to you
4. Wait ~2 minutes for setup

### Run Database Schema
1. In your Supabase Dashboard, go to **SQL Editor** (left sidebar)
2. Click "New Query"
3. Copy entire contents of `supabase/schema.sql`
4. Paste and click "Run"
5. You should see "Success. No rows returned"

### Seed Outfit Data
1. Still in SQL Editor, click "New Query"
2. Copy entire contents of `supabase/seed.sql`
3. Paste and click "Run"
4. Verify: Go to **Table Editor** → `outfits` → should see 22 rows

### Get API Keys
1. Go to **Settings** (bottom left gear icon)
2. Click **API**
3. Copy these two values:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon/public key**: `eyJhbG...` (long string)

## Step 2: Google OAuth Setup (10 minutes)

### Create Google Cloud Project
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click "Select a Project" → "New Project"
3. Name: `Wearvo`
4. Click "Create"

### Enable Google+ API
1. In the search bar, type "Google+ API"
2. Click on it → "Enable"

### Create OAuth Credentials
1. Go to **APIs & Services** → **Credentials**
2. Click "+ CREATE CREDENTIALS" → "OAuth client ID"
3. If prompted, configure OAuth consent screen:
   - User Type: External
   - App name: Wearvo
   - User support email: your email
   - Developer contact: your email
   - Click "Save and Continue"
   - Scopes: Skip (click "Save and Continue")
   - Test users: Add your email
   - Click "Save and Continue"

4. Back to OAuth client:
   - Application type: Web application
   - Name: Wearvo Web
   - **Authorized JavaScript origins**:
     - `http://localhost:3000`
     - `http://localhost:3001`
   - **Authorized redirect URIs**:
     - `https://YOUR-PROJECT-ID.supabase.co/auth/v1/callback`
     - (Replace YOUR-PROJECT-ID with actual Supabase project ID)
   - Click "Create"

5. Copy the **Client ID** and **Client Secret**

### Configure Supabase Google Provider
1. Back to Supabase Dashboard
2. Go to **Authentication** → **Providers**
3. Find "Google" → Toggle it ON
4. Paste:
   - **Client ID**: from Google Cloud
   - **Client Secret**: from Google Cloud
5. **Redirect URL** should already be filled (copy it if you haven't already)
6. Click "Save"

## Step 3: Local Development Setup (2 minutes)

### Install Dependencies
```bash
cd wearvo
npm install
```

### Configure Environment Variables
1. Copy `.env.example` to `.env.local`:
   ```bash
   cp .env.example .env.local
   ```

2. Edit `.env.local`:
   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
   ```

### Run Development Server
```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000)

## Step 4: Test the App

### Test Flow
1. **Landing Page**: Should show Wearvo branding
2. **Try Now**: Click CTA button
3. **Upload**: Upload any photo (it's client-side only for MVP)
4. **Style**: Select "Casual" (or any style)
5. **Color**: Optionally pick a color
6. **Results**: Should show 6-8 outfit recommendations
7. **Buy Now**: Click on an outfit → should prompt login
8. **Sign In**: Click "Sign in with Google"
9. **After Login**: Should redirect back and open shopping link

## Step 5: Deploy to Vercel (5 minutes)

### Push to GitHub
```bash
git init
git add .
git commit -m "Initial Wearvo MVP"
# Create repo on GitHub first, then:
git remote add origin https://github.com/yourusername/wearvo.git
git push -u origin main
```

### Deploy on Vercel
1. Go to [vercel.com](https://vercel.com)
2. Sign in with GitHub
3. Click "Add New Project"
4. Import your `wearvo` repository
5. **Configure Project**:
   - Framework Preset: Next.js (auto-detected)
   - Root Directory: `./` (default)
6. **Environment Variables** (click to expand):
   - Add `NEXT_PUBLIC_SUPABASE_URL`
   - Add `NEXT_PUBLIC_SUPABASE_ANON_KEY`
7. Click "Deploy"

### Update Production OAuth
1. After deploy completes, copy your Vercel URL
2. Go back to Google Cloud Console
3. Add your production URL to:
   - **Authorized JavaScript origins**: `https://your-app.vercel.app`
   - **Authorized redirect URIs**: `https://YOUR-PROJECT-ID.supabase.co/auth/v1/callback`
4. In Supabase:
   - Go to **Authentication** → **URL Configuration**
   - Set **Site URL** to your Vercel URL
   - Click "Save"

## Troubleshooting

### "Invalid supabaseUrl" error
- Make sure `.env.local` has valid URLs
- Run `npm run dev` after setting env vars

### Google OAuth not working
- Verify redirect URI in Google Cloud matches Supabase
- Check that Google+ API is enabled
- Make sure your email is in test users

### Database errors
- Re-run `schema.sql` in Supabase SQL Editor
- Check RLS policies are enabled

### Build fails
- Run `npm run build` to check for errors
- Ensure all TypeScript errors are fixed

## File Structure Overview

```
wearvo/
├── src/
│   ├── app/              # Next.js App Router pages
│   │   ├── auth/         # Login, callback, error pages
│   │   ├── dashboard/    # User dashboard
│   │   ├── results/      # Outfit recommendations
│   │   ├── try/          # Upload + preferences flow
│   │   ├── page.tsx      # Landing page
│   │   └── layout.tsx    # Root layout
│   ├── components/       # Reusable React components
│   │   └── Header.tsx
│   └── lib/              # Utilities
│       ├── auth.ts       # Auth functions
│       ├── outfits.ts    # Outfit fetching
│       └── supabase.ts   # Supabase client
├── supabase/
│   ├── schema.sql        # Database tables
│   └── seed.sql          # Sample outfits
├── .env.local            # Your env vars (gitignored)
├── .env.example          # Template
└── README.md             # This file
```

## Next Steps

After setup:
1. Add your own outfit data in Supabase Table Editor
2. Customize colors/branding in `globals.css`
3. Add real shopping affiliate links
4. Consider adding image upload to Supabase Storage

## Support

For issues:
- Check Supabase logs: Dashboard → Logs
- Check browser console for client errors
- Verify all environment variables are set
