using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace SmallHours
{
    [RequireComponent(typeof(RawImage))]
    public sealed class MaskTransitionController : MonoBehaviour
    {
        public Shader transitionShader;
        public Texture outgoing, incoming, mask;
        [Range(0.002f, 0.35f)] public float smoothness = 0.035f;
        public Color edgeGlowColor = new Color(1f, 0.68f, 0.2f, 0.8f);
        public bool reverse, playOnStart;
        [Min(0.001f)] public float duration = 0.7f;
        private Material effect;
        private RawImage view;
        private Coroutine running;

        void Start() { if (playOnStart) Play(); }

        public void Play() { Play(outgoing, incoming, mask, duration); }

        public void Play(Texture from, Texture to, Texture wipe, float seconds = 0.7f)
        {
            if (!transitionShader || !from || !to || !wipe)
            {
                Debug.LogError("Assign transitionShader, outgoing, incoming and mask.", this);
                return;
            }
            if (running != null) StopCoroutine(running);
            if (!effect) effect = new Material(transitionShader);
            view = GetComponent<RawImage>();
            view.material = effect;
            view.texture = from;
            effect.SetTexture("_NextTex", to);
            effect.SetTexture("_MaskTex", wipe);
            effect.SetColor("_EdgeGlowColor", edgeGlowColor);
            effect.SetFloat("_Smoothness", smoothness);
            effect.SetFloat("_Reverse", reverse ? 1f : 0f);
            running = StartCoroutine(Animate(Mathf.Max(0.001f, seconds)));
        }

        IEnumerator Animate(float seconds)
        {
            for (float elapsed = 0; elapsed < seconds; elapsed += Time.unscaledDeltaTime)
            {
                effect.SetFloat("_Progress", elapsed / seconds);
                yield return null;
            }
            effect.SetFloat("_Progress", 1f);
            running = null;
        }

        void OnDestroy() { if (effect) Destroy(effect); }
    }
}
