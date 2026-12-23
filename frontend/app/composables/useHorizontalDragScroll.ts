import { onBeforeUnmount, onMounted, ref, watch, type Ref } from 'vue'

const DRAG_THRESHOLD_PX = 6
const CLICK_SUPPRESSION_MS = 150

export function useHorizontalDragScroll(trackRef: Ref<HTMLElement | null>) {
  const isDragging = ref(false)
  const isScrollable = ref(false)

  let attachedTrack: HTMLElement | null = null
  let resizeObserver: ResizeObserver | null = null
  let activePointerId: number | null = null
  let startX = 0
  let startY = 0
  let startScrollLeft = 0
  let dragStarted = false
  let suppressClick = false
  let suppressClickTimer: number | undefined
  let previousScrollSnapType = ''

  function updateScrollable() {
    const track = trackRef.value
    isScrollable.value = Boolean(track && track.scrollWidth > track.clientWidth + 1)
  }

  function clearSuppressClickTimer() {
    if (suppressClickTimer === undefined) return
    window.clearTimeout(suppressClickTimer)
    suppressClickTimer = undefined
  }

  function scheduleClickSuppressionReset() {
    clearSuppressClickTimer()
    suppressClickTimer = window.setTimeout(() => {
      suppressClick = false
      suppressClickTimer = undefined
    }, CLICK_SUPPRESSION_MS)
  }

  function suppressNextClick() {
    suppressClick = true
    scheduleClickSuppressionReset()
  }

  function releasePointerCapture(track: HTMLElement | null, pointerId: number | null) {
    if (!track || pointerId === null) return
    try {
      if (track.hasPointerCapture(pointerId)) track.releasePointerCapture(pointerId)
    } catch {
    }
  }

  function removeWindowPointerListeners() {
    window.removeEventListener('pointermove', handlePointerMove)
    window.removeEventListener('pointerup', handlePointerUp)
    window.removeEventListener('pointercancel', handlePointerUp)
    window.removeEventListener('blur', handleWindowBlur)
  }

  function resetPointerState() {
    const track = attachedTrack
    const pointerId = activePointerId
    const wasDragging = dragStarted

    removeWindowPointerListeners()
    releasePointerCapture(track, pointerId)

    if (track && wasDragging) {
      track.style.scrollSnapType = previousScrollSnapType
    }

    activePointerId = null
    dragStarted = false
    isDragging.value = false
    previousScrollSnapType = ''

    return wasDragging
  }

  function finishPointerInteraction() {
    const wasDragging = resetPointerState()
    if (wasDragging) suppressNextClick()
  }

  function handlePointerDown(event: PointerEvent) {
    const track = attachedTrack
    if (!track || event.pointerType !== 'mouse' || event.button !== 0) return
    if (track.scrollWidth <= track.clientWidth + 1) return

    if (activePointerId !== null) finishPointerInteraction()
    suppressClick = false
    clearSuppressClickTimer()

    activePointerId = event.pointerId
    startX = event.clientX
    startY = event.clientY
    startScrollLeft = track.scrollLeft
    dragStarted = false

    window.addEventListener('pointermove', handlePointerMove, { passive: false })
    window.addEventListener('pointerup', handlePointerUp)
    window.addEventListener('pointercancel', handlePointerUp)
    window.addEventListener('blur', handleWindowBlur)
  }

  function handlePointerMove(event: PointerEvent) {
    if (event.pointerId !== activePointerId) return
    const track = attachedTrack
    if (!track) return

    const deltaX = event.clientX - startX
    const deltaY = event.clientY - startY

    if (!dragStarted) {
      if (Math.abs(deltaX) < DRAG_THRESHOLD_PX && Math.abs(deltaY) < DRAG_THRESHOLD_PX) return
      if (Math.abs(deltaY) > Math.abs(deltaX)) {
        resetPointerState()
        suppressNextClick()
        return
      }

      dragStarted = true
      isDragging.value = true
      previousScrollSnapType = track.style.scrollSnapType
      track.style.scrollSnapType = 'none'
      window.getSelection()?.removeAllRanges()
      try {
        track.setPointerCapture(event.pointerId)
      } catch {
      }
    }

    if (event.cancelable) event.preventDefault()
    track.scrollLeft = startScrollLeft - deltaX
  }

  function handlePointerUp(event: PointerEvent) {
    if (event.pointerId !== activePointerId) return
    finishPointerInteraction()
  }

  function handleWindowBlur() {
    if (activePointerId !== null) finishPointerInteraction()
  }

  function handleClickCapture(event: MouseEvent) {
    if (!suppressClick) return
    suppressClick = false
    clearSuppressClickTimer()
    event.preventDefault()
    event.stopPropagation()
    event.stopImmediatePropagation()
  }

  function handleDragStart(event: DragEvent) {
    event.preventDefault()
  }

  function detachTrack() {
    if (!attachedTrack) return
    attachedTrack.removeEventListener('pointerdown', handlePointerDown)
    attachedTrack.removeEventListener('click', handleClickCapture, true)
    attachedTrack.removeEventListener('dragstart', handleDragStart, true)
    attachedTrack = null
  }

  function attachTrack() {
    const nextTrack = trackRef.value
    if (nextTrack === attachedTrack) return

    if (activePointerId !== null) resetPointerState()
    detachTrack()
    resizeObserver?.disconnect()
    resizeObserver = null

    attachedTrack = nextTrack
    if (!attachedTrack) {
      isScrollable.value = false
      return
    }

    attachedTrack.addEventListener('pointerdown', handlePointerDown)
    attachedTrack.addEventListener('click', handleClickCapture, true)
    attachedTrack.addEventListener('dragstart', handleDragStart, true)

    if (typeof ResizeObserver !== 'undefined') {
      resizeObserver = new ResizeObserver(updateScrollable)
      resizeObserver.observe(attachedTrack)
    }
    updateScrollable()
  }

  onMounted(() => {
    attachTrack()
    window.addEventListener('resize', updateScrollable)
  })

  watch(trackRef, attachTrack, { flush: 'post' })

  onBeforeUnmount(() => {
    if (activePointerId !== null) resetPointerState()
    clearSuppressClickTimer()
    detachTrack()
    resizeObserver?.disconnect()
    resizeObserver = null
    window.removeEventListener('resize', updateScrollable)
  })

  return {
    isDragging,
    isScrollable,
    updateScrollable,
  }
}
