const modal = document.querySelector('dialog')
const controls = document.querySelector('#filters')
const views = [...document.querySelectorAll('.view')]
const photo = document.querySelector('#full')
let index = 0
let visible = views
function show(i) {
  index = (i + visible.length) % visible.length
  const view = visible[index]
  photo.alt = view.querySelector('img').alt
  photo.src = view.href
  document.querySelector('#count').textContent = (index + 1) + ' / ' + visible.length
  document.querySelector('#caption').textContent = view.querySelector('.name').textContent
  document.querySelector('#description').textContent = view.dataset.note
}
if (modal.showModal) {
  controls.hidden = false
  controls.addEventListener('click', event => {
    const choice = event.target.closest('button')
    if (!choice) return
    for (const b of controls.children) b.setAttribute('aria-pressed', String(b === choice))
    for (const view of views) view.hidden = choice.textContent !== 'All views' && view.dataset.group !== choice.textContent
    visible = views.filter(v => !v.hidden)
  })
  for (const view of views) view.addEventListener('click', event => {
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return
    event.preventDefault()
    show(visible.indexOf(view))
    modal.showModal()
  })
  document.querySelector('#close').onclick = () => modal.close()
  document.querySelector('#prev').onclick = () => show(index - 1)
  document.querySelector('#next').onclick = () => show(index + 1)
  modal.addEventListener('keydown', event => {
    if (event.key === 'ArrowLeft') show(index - 1)
    if (event.key === 'ArrowRight') show(index + 1)
  })
  let start
  photo.addEventListener('touchstart', e => { start = e.touches[0].clientX }, {passive:true})
  photo.addEventListener('touchend', e => {
    const dx = e.changedTouches[0].clientX - start
    if (Math.abs(dx) > 50) show(index - Math.sign(dx))
  }, {passive:true})
}
