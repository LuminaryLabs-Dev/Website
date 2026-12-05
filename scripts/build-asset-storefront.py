#!/usr/bin/env python3
"""Render the static storefront from the public catalog and taxonomy. No network or commerce writes."""
import argparse, html, json, re
from pathlib import Path
from collections import Counter

ESC = lambda s: html.escape(str(s), quote=True)
GLYPHS = {
 'mountain':'<path d="m2 19 7-11 4 6 3-4 6 9H2Z"/><path d="m7 11 2 3 2-3"/><circle cx="17" cy="5" r="2"/>',
 'cube':'<path d="m12 2 9 5v10l-9 5-9-5V7l9-5Z M3 7l9 5 9-5M12 12v10"/>',
 'sun':'<circle cx="12" cy="12" r="4"/><path d="M12 2v3m0 14v3M2 12h3m14 0h3M5 5l2 2m10 10 2 2M5 19l2-2M17 7l2-2"/>',
 'layers':'<path d="m12 3 9 5-9 5-9-5 9-5ZM3 12l9 5 9-5M3 16l9 5 9-5"/>',
 'spark':'<path d="m12 2 2.8 7.2L22 12l-7.2 2.8L12 22l-2.8-7.2L2 12l7.2-2.8L12 2Z"/>',
 'pixels':'<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><path d="M17 14v7m-3-3h7"/>',
 'code':'<path d="m8 6-6 6 6 6m8-12 6 6-6 6m-3-15-2 18"/>',
 'wave':'<path d="M2 12h2l3-7 4 14 4-14 3 7h4"/>',
}
SEARCH='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/></svg>'

def safe_asset_url(value):
    if not isinstance(value,str) or not value.startswith('/assets/') or '..' in value or not re.fullmatch(r'/assets/[A-Za-z0-9._/-]+',value):
        raise ValueError(f'Unexpected public asset URL: {value!r}')
    return ESC(value)

def ready_products(catalog,categories):
    valid={c['id'] for c in categories}
    result=[]
    for p in catalog.get('products',[]):
        # This storefront currently publishes evaluation previews only. Paid listings
        # require an explicitly authorized commerce release, not just a JSON flag.
        if p.get('status')!='draft-preview' or not p.get('sampler'):
            continue
        cats=[p.get('category')]
        if p['slug']=='medieval-marketplace': cats += ['environments']
        cats=list(dict.fromkeys(c for c in cats if c in valid))
        if not cats: raise ValueError('Unmapped category for '+p['slug'])
        for url in [p['product_url'],p['preview'],p['sampler']['file']]: safe_asset_url(url)
        result.append((p,cats))
    return result

def render_card(p,cats,index,categories):
    names={c['id']:c['name'] for c in categories}
    sampler=p['sampler']; source=p.get('full_collection',{})
    name=ESC(p['name']); url=safe_asset_url(p['product_url']); image=safe_asset_url(p['preview']); download=safe_asset_url(sampler['file'])
    count=len(sampler.get('model_ids',[])); models=source.get('draft_models')
    desc=(f'Market structures, furniture and props. Explore {models} draft models and evaluate four representative GLBs.' if p['slug']=='medieval-marketplace' else 'Explore this draft collection and its available evaluation sampler.')
    keywords=' '.join([p['name'],desc,sampler.get('format',''),*(c['keywords'] for c in categories if c['id'] in cats)])
    if p['slug']=='medieval-marketplace': keywords+=' stall chest stool signpost crate barrel cart low poly medieval market'
    meta=''.join(f'<span>{ESC(v)}</span>' for v in [f'{count} sample models',sampler.get('format','ZIP'),f'v{sampler.get("version", "")}',names[cats[0]]])
    return f'''<article class="sf-card" data-product data-categories="{ESC(' '.join(cats))}" data-availability="sample" data-search="{ESC(keywords)}" data-name="{name}" data-order="{index}">
      <a class="sf-card-art" href="{url}"><img src="{image}" width="540" height="360" alt="Preview of {name}"><span class="sf-tag">Evaluation sampler</span></a>
      <div class="sf-card-copy"><h3><a href="{url}">{name}</a></h3><p>{ESC(desc)}</p><div class="sf-card-meta">{meta}</div><div class="sf-card-price">Free<small>Private evaluation only</small></div><a class="sf-btn sf-btn-primary" href="{url}">View collection</a><a class="sf-download" href="{download}" download>Download sample ↓</a></div></article>'''

def render(catalog,categories):
    products=ready_products(catalog,categories)
    counts=Counter(c for _,cats in products for c in cats)
    tiles='\n'.join(f'''<button type="button" class="sf-category" data-category-tile data-category-filter="{ESC(c['id'])}" data-category-name="{ESC(c['name'])}" aria-pressed="false"><span class="sf-glyph sf-tone-{ESC(c['tone'])}"><svg viewBox="0 0 24 24" aria-hidden="true">{GLYPHS[c['glyph']]}</svg></span><span><span class="sf-category-name">{ESC(c['name'])}</span><span class="sf-category-description">{ESC(c['description'])}</span></span></button>''' for c in categories)
    side=[f'<button type="button" data-category-filter="all" data-category-name="All assets" aria-pressed="true">All assets <span class="sf-count">{len(products)}</span></button>']
    side += [f'<button type="button" data-category-filter="{ESC(c["id"])}" data-category-name="{ESC(c["name"])}" aria-pressed="false">{ESC(c["name"])} <span class="sf-count">{counts[c["id"]]}</span></button>' for c in categories]
    cards='\n'.join(render_card(p,cats,i,categories) for i,(p,cats) in enumerate(products))
    featured=next((p for p,_ in products if p['slug']=='medieval-marketplace'),products[0][0] if products else None)
    if featured:
        f_url=safe_asset_url(featured['product_url']); f_img=safe_asset_url(featured['preview']); f_name=ESC(featured['name'])
        feature=f'''<div class="sf-feature"><figure class="sf-feature-card"><a href="{f_url}"><img src="{f_img}" width="540" height="360" alt="Actual draft renders from {f_name}"></a><figcaption><strong>{f_name}</strong><span>Evaluation preview</span></figcaption></figure></div>'''
        feature_action=f'<a class="sf-btn sf-btn-secondary" href="{f_url}">Featured collection</a>'
    else: feature=''; feature_action=''
    return f'''<main id="main" tabindex="-1" class="sf-store" data-storefront>
<div class="sf-top"><div class="sf-wrap sf-top-inner"><a class="sf-wordmark" href="/assets/">Luminary <span>Assets</span></a><nav class="sf-tabs" aria-label="Asset store"><a href="#catalog" aria-current="page">Shop</a><a href="#collections">Collections</a><a href="#catalog" data-show-samples>Free samples</a><a href="#customer-library">My Assets</a></nav><span class="sf-state">Evaluation storefront</span></div></div>
<div class="sf-wrap">
<section class="sf-hero" aria-labelledby="store-title"><div class="sf-hero-copy"><p class="sf-kicker">Luminary Labs / Creator library</p><h1 id="store-title">Build worlds.<br>Make them yours.</h1><p>Original environments, models, shaders, visual effects and tools, designed for creators building games and interactive experiences.</p><div class="sf-actions"><a class="sf-btn sf-btn-primary" href="#collections">Explore collections</a>{feature_action}</div></div>{feature}</section>
<section class="sf-section" id="collections" aria-labelledby="collections-title"><div class="sf-section-head"><div><p class="sf-kicker">Browse by discipline</p><h2 id="collections-title">Find the right assets</h2><p>Explore the studio’s core asset disciplines. Categories expand as collections qualify for release.</p></div></div><div class="sf-categories">{tiles}</div></section>
<section class="sf-section" id="catalog" aria-labelledby="catalog-title"><div class="sf-section-head"><div><p class="sf-kicker">The catalog</p><h2 id="catalog-title">Explore assets</h2><p>Direct previews and evaluation packages currently listed by Luminary Labs.</p></div></div>
<div class="sf-catalog"><aside class="sf-sidebar" aria-label="Catalog categories"><h3>Categories</h3>{''.join(side)}</aside><div>
<div class="sf-controls"><label class="sf-search">{SEARCH}<span class="sf-screen-reader">Search assets</span><input type="search" data-search placeholder="Search assets…" autocomplete="off"></label><label><span class="sf-screen-reader">Availability</span><select data-availability><option value="all">All availability</option><option value="sample">Free evaluation</option></select></label><label><span class="sf-screen-reader">Sort assets</span><select data-sort><option value="featured">Featured first</option><option value="name">Name A–Z</option></select></label></div>
<div class="sf-results-bar"><div><strong data-results-title>All assets</strong> · <span data-results aria-live="polite">{len(products)} {'collection' if len(products)==1 else 'collections'} available to explore</span></div><button data-reset type="button" hidden>Clear filters</button></div>
<div class="sf-products" data-products>{cards}</div>
<div class="sf-empty" data-empty {'hidden' if products else ''}><h3>No matching collections</h3><p data-empty-text>No collections are listed for this category yet.</p><button type="button" class="sf-btn" data-empty-reset>See all assets</button></div>
<div class="sf-release-note"><strong>Store opening in stages.</strong> Commercial checkout is not enabled. Evaluation downloads do not grant commercial rights; target-engine certification is product-specific.</div></div></div></section>
<section class="sf-section sf-foot" aria-label="Store information"><div id="customer-library"><h3>My Assets</h3><p>Customer accounts, purchase history and commercial downloads will be available after checkout and secure delivery are validated. No account is required for the current evaluation sampler.</p></div><div><h3>Created by Luminary Labs</h3><p>Assets grow from our own game development, technical art and reusable systems. New collections are listed after source review, compatibility checks and release approval.</p></div></section>
</div></main>'''

def build(repo):
    repo=Path(repo)
    path=repo/'assets/index.html'
    catalog=json.loads((repo/'assets/catalog.json').read_text())
    categories=json.loads((repo/'assets/storefront-categories.json').read_text())
    if catalog.get('checkout',{}).get('configured') or catalog.get('checkout',{}).get('paid_downloads_enabled'):
        raise ValueError('Commerce configuration has changed; review storefront contract before regenerating.')
    text=path.read_text(encoding='utf-8')
    # Preserve exact shared navigation and footer blocks, replacing only the former store body.
    start='<!-- site:extras:end -->'; end='<!-- site:footer:start -->'
    if text.count(start)!=1 or text.count(end)!=1 or text.index(start)>text.index(end): raise ValueError('Unexpected site shell markers; refusing to overwrite.')
    new=text[:text.index(start)+len(start)]+'\n'+render(catalog,categories)+'\n'+text[text.index(end):]
    new=new.replace('class="ll-site asset-store"','class="ll-site asset-store-front"')
    new=re.sub(r'<link rel="stylesheet" href="/assets/(?:asset-store\.css|storefront-v2\.css)(?:\?[^"\n]*)?">','<link rel="stylesheet" href="/assets/storefront-v2.css?v=20261205">',new)
    new=re.sub(r'<script defer src="/assets/(?:asset-store|storefront-v2)\.js(?:\?[^"\n]*)?"></script>','<script defer src="/assets/storefront-v2.js?v=20261205"></script>',new)
    new=new.replace('3D models, shaders, VFX and developer tools from Luminary Labs. Explore our first free medieval market evaluation pack.','Original 3D environments, props, skyboxes, shaders, VFX, pixel art and developer tools from Luminary Labs. Explore available evaluation collections.')
    if 'storefront-v2.css' not in new or 'storefront-v2.js' not in new or 'asset-store-front' not in new: raise ValueError('Could not update storefront dependencies.')
    path.write_text(new,encoding='utf-8')

if __name__=='__main__':
    parser=argparse.ArgumentParser(); parser.add_argument('--repo',default=str(Path(__file__).resolve().parents[1])); args=parser.parse_args(); build(args.repo)
