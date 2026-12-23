use glslang::*;
fn main(){
    let c=Compiler::acquire().unwrap(); let mut bad=0;
    for f in std::env::args().skip(1){
        let s=ShaderSource::try_from(std::fs::read_to_string(&f).unwrap()).unwrap();
        let o=CompilerOptions{target:Target::Vulkan{version:VulkanVersion::Vulkan1_1,spirv_version:SpirvVersion::SPIRV1_3},..Default::default()};
        let r=ShaderInput::new(&s,ShaderStage::Compute,&o,None::<&[(&str,Option<&str>)]>,None).and_then(|i|Shader::new(c,i).parse()).and_then(|sh|sh.compile()).map_err(|e|format!("{e}"));
        match r{ Ok(w)=>{ let b:Vec<u8>=w.iter().flat_map(|x|x.to_le_bytes()).collect(); std::fs::write(f.replace(".comp",".spv"),b).unwrap(); }
                 Err(e)=>{ bad+=1; println!("== {f}\n{e}"); } }
    }
    std::process::exit(if bad>0 {1} else {0});
}
