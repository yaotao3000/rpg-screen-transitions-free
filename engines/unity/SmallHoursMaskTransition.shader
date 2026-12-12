Shader "Small Hours/Mask Transition"
{
    Properties
    {
        [PerRendererData] _MainTex ("Outgoing (RawImage)", 2D) = "white" {}
        _NextTex ("Incoming", 2D) = "white" {}
        _MaskTex ("Mask (linear)", 2D) = "gray" {}
        _Progress ("Progress", Range(0,1)) = 0
        _Smoothness ("Feather", Range(0.002,0.35)) = 0.035
        _EdgeGlowColor ("Glow (alpha = intensity)", Color) = (1,0.68,0.2,0.8)
        [Toggle] _Reverse ("Reverse mask", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "IgnoreProjector"="True" }
        Cull Off ZWrite Off ZTest [unity_GUIZTestMode]
        Blend SrcAlpha OneMinusSrcAlpha
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            struct appdata { float4 vertex : POSITION; float2 uv : TEXCOORD0; float4 color : COLOR; };
            struct v2f { float4 vertex : SV_POSITION; float2 uv : TEXCOORD0; float4 color : COLOR; };
            sampler2D _MainTex, _NextTex, _MaskTex;
            float _Progress, _Smoothness, _Reverse;
            float4 _EdgeGlowColor;
            v2f vert(appdata v) {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.color = v.color;
                return o;
            }
            float4 frag(v2f i) : SV_Target {
                float m = tex2D(_MaskTex,i.uv).r;
                m = lerp(m,1.0-m,step(0.5,_Reverse));
                float w = max(_Smoothness,0.002);
                float t = smoothstep(-w,w,lerp(-w,1.0+w,_Progress)-m);
                float4 c = lerp(tex2D(_MainTex,i.uv),tex2D(_NextTex,i.uv),t);
                c.rgb += _EdgeGlowColor.rgb * (_EdgeGlowColor.a * 4.0*t*(1.0-t));
                return c*i.color;
            }
            ENDCG
        }
    }
    Fallback Off
}
