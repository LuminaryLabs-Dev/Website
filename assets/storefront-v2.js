(() => {
  'use strict';
  const root = document.querySelector('[data-storefront]');
  if (!root) return;
  const cards = [...root.querySelectorAll('[data-product]')];
  const filters = [...root.querySelectorAll('[data-category-filter]')];
  const search = root.querySelector('[data-search]');
  const availability = root.querySelector('[data-availability]');
  const sort = root.querySelector('[data-sort]');
  const shelf = root.querySelector('[data-products]');
  const results = root.querySelector('[data-results]');
  const title = root.querySelector('[data-results-title]');
  const empty = root.querySelector('[data-empty]');
  const emptyText = root.querySelector('[data-empty-text]');
  const reset = root.querySelector('[data-reset]');
  const categoryNames = new Map(filters.map(b => [b.dataset.categoryFilter,b.dataset.categoryName]));
  let category = 'all';
  function update() {
    const query = search.value.trim().toLocaleLowerCase();
    let count = 0;
    const shown = cards.filter(card => {
      const match = (category === 'all' || card.dataset.categories.split(' ').includes(category)) &&
        (availability.value === 'all' || card.dataset.availability === availability.value) &&
        (!query || card.dataset.search.toLocaleLowerCase().includes(query));
      card.hidden = !match;
      if (match) count++;
      return match;
    });
    if (sort.value === 'name') shown.sort((a,b)=>a.dataset.name.localeCompare(b.dataset.name));
    else shown.sort((a,b)=>Number(a.dataset.order)-Number(b.dataset.order));
    for (const card of shown) shelf.append(card);
    for (const filter of filters) filter.setAttribute('aria-pressed',String(filter.dataset.categoryFilter===category));
    title.textContent = categoryNames.get(category) || 'All assets';
    results.textContent = `${count} ${count === 1 ? 'collection' : 'collections'} available to explore`;
    empty.hidden = count !== 0;
    emptyText.textContent = query || availability.value !== 'all' ? 'No collections match these filters. Clear filters to see the available catalog.' : 'No collection in this category is listed for direct evaluation yet. Explore the available catalog for current previews.';
    reset.hidden = category === 'all' && !query && availability.value === 'all' && sort.value === 'featured';
  }
  function selectCategory(value,scroll=false) {
    if (!categoryNames.has(value)) return;
    category = value;
    update();
    if (scroll) root.querySelector('#catalog').scrollIntoView({block:'start',behavior:'auto'});
  }
  for (const button of filters) button.addEventListener('click',()=>selectCategory(button.dataset.categoryFilter,button.hasAttribute('data-category-tile')));
  search.addEventListener('input',update);
  availability.addEventListener('change',update);
  sort.addEventListener('change',update);
  for (const button of root.querySelectorAll('[data-reset],[data-empty-reset]')) button.addEventListener('click',()=>{category='all';search.value='';availability.value='all';sort.value='featured';update();});
  for (const link of root.querySelectorAll('[data-show-samples]')) link.addEventListener('click',()=>{category='all';search.value='';availability.value='sample';update();});
  update();
})();
