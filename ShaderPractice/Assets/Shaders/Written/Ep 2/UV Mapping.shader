Shader"Basics/UVMapping"
{
	Properties
	{
		//The first name is a shader friendly name that will be used within the file
		//The second name is the human friendly name which will be displayed
		_BaseColor("Base Color", Color) = (1,1,1,1)
		_BaseTexture("Base Texture", 2D) = "white" {}
	}
	SubShader //The pass
	{
		Tags //Key-value pairs of data, determines how and when to use a given subshader or pass
		{
			"RenderPipeline" = "UniversalPipeline" //determines what pipeline this is used in
			"RenderType" = "Opaque" //determines if the object is transparent or opaque
			"Queue" = "Geometry" //determines when in the render Queue this will be rendered 
			//Geometry value means that our object renders alongside all of the opaque objects and before the transparent ones
		}

		Pass //Signifies the start of a render pass
		{

			//We have now started to use HLSL instead
			//We initiate an hlsl program by saying
			HLSLPROGRAM


			#pragma vertex vert
			#pragma fragment frag
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			
			//here is how were saying how stuff should get drawn
			//importing a package for the shader to interact with unity

			//Declaring variables within the shader, this should match the first name of the property you gave it
			CBUFFER_START(UnityPerMaterial)
				float4 _BaseColor;
				float4 _BaseTexture_ST;
			CBUFFER_END

			TEXTURE2D(_BaseTexture);
			SAMPLER(sampler_BaseTexture);
			//Holds all of the variables passed from the mesh to the vertex shader
			struct appdata
			{
				//This variable is used so that we can take the position of a vertex from the mesh and send it to the vertex shader
				float4 positionOS : POSITION; //called positionOS as its position Object space
			   float2 uv : TEXCOORD0;
				//By using a specific HLSL syntax called a semantic, we can tell the gpu to map the position of the vertex to this variable
			};

			//Holds all of the variables passed from the vertex shader to the fragment shader
			struct v2f
			{
				//This variable is used so that we can take the position of a vertex from clipspace
				float4 positionCS : SV_POSITION;
				//We map this to the positionCS variable using the SV_POSITION command, as it signifies to the rasterizer which position data
				//to use when converting the position data into pixels
				float2 uv : TEXCOORD0;
			};

			//Vertex shader that takes an appdata and returns a v2f
			v2f vert(appdata v)
			{
				v2f output = (v2f) 0 ; //Default value
				output.positionCS = TransformObjectToHClip(v.positionOS.xyz);
				output.uv = TRANSFORM_TEX(v.uv, _BaseTexture);
				return output;
			}
			//Fragment Shader! We can take stuff and change it to be 
			float4 frag(v2f pos) : SV_Target
			{
				float4 textureColor = SAMPLE_TEXTURE2D(_BaseTexture, sampler_BaseTexture, pos.uv);
				return textureColor * _BaseColor;
				
			}

			//We end the program by saying
			ENDHLSL
		}
	}
}