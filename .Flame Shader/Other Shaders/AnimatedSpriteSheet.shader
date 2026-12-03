
Shader "Custom/AnimatedSpriteSheet_Centered"
{
    Properties
    {
        _MainTex ("Sprite Sheet", 2D) = "white" {}

        _Columns ("Columns", Float) = 5
        _Rows ("Rows", Float) = 5

        _Speed ("Animation Speed (FPS)", Range(0, 60)) = 14.9
        _StartFrame ("Start Frame", Float) = 0

        _Tint ("Tint Color", Color) = (1,1,1,1)

        _EmissionColor ("Emission Color", Color) = (1,1,1,1)
        _EmissionStrength ("Emission Strength", Range(0, 10)) = 1

        _Cutoff ("Alpha Cutoff", Range(0, 1)) = 0.01

        _AspectX ("Aspect Width", Float) = 1
        _AspectY ("Aspect Height", Float) = 1

        _FrameInset ("Frame Edge Padding", Range(0, 2)) = 0.5
    }

    SubShader
    {
        Tags
        {
            "Queue" = "AlphaTest"
            "RenderType" = "TransparentCutout"
        }

        Cull Off
        ZWrite On

        CGPROGRAM

        #pragma surface surf Standard fullforwardshadows alphatest:_Cutoff vertex:vert
        #pragma target 3.0

        sampler2D _MainTex;

        float _Columns;
        float _Rows;
        float _Speed;
        float _StartFrame;

        fixed4 _Tint;
        fixed4 _EmissionColor;
        half _EmissionStrength;

        float _AspectX;
        float _AspectY;
        float _FrameInset;

        // Aspect ratio adjusts geometry only.
        // UV coordinates remain centered.
        void vert(inout appdata_full v)
        {
            float aspect = max(0.0001, _AspectX)
                         / max(0.0001, _AspectY);

            v.vertex.x *= aspect;
        }

        struct Input
        {
            float2 uv_MainTex;
        };

        void surf(Input IN, inout SurfaceOutputStandard o)
        {
            // Sprite sheet dimensions
            float columns = max(1.0, _Columns);
            float rows = max(1.0, _Rows);

            float totalFrames = columns * rows;

            // Calculate current animation frame
            float frame = floor(_Time.y * _Speed + _StartFrame);

            frame = fmod(
                fmod(frame, totalFrames) + totalFrames,
                totalFrames
            );

            // Find frame position
            float column = fmod(frame, columns);
            float row = floor(frame / columns);

            // Top-to-bottom frame ordering
            row = rows - 1.0 - row;

            // Keep UVs inside the individual frame.
            // This helps prevent neighboring frame bleeding.
            float2 localUV = IN.uv_MainTex;

            float2 inset = _FrameInset / float2(256.0, 256.0);

            localUV = lerp(inset, 1.0 - inset, localUV);

            // Map UVs into the selected sprite cell
            float2 frameUV;

            frameUV.x = (column + localUV.x) / columns;
            frameUV.y = (row + localUV.y) / rows;

            // Sample selected frame
            fixed4 tex = tex2D(_MainTex, frameUV) * _Tint;

            // Alpha clipping
            o.Alpha = tex.a;

            // Sprite color
            o.Albedo = tex.rgb;

            // Emission
            o.Emission = tex.rgb * _EmissionColor.rgb
                       * _EmissionStrength;

            // Standard lighting
            o.Metallic = 0;
            o.Smoothness = 0;
        }

        ENDCG
    }

    FallBack "Transparent/Cutout/VertexLit"
}
