//! (arc-vi) The geometry shader that hands a pixel program its triangle on a
//! host without barycentrics (Intel Arc: `BarycentricsSupported` false).
//!
//! A pixel program that reads the console's I and J as values is translated
//! to solve them ([`super::lower`]'s `emulated_barycentric`): from the pixel's
//! clip-space position, interpolated in the mode it asked for
//! ([`super::BARY_CLIP`]), and the triangle's three corners in clip space,
//! constant over it ([`super::BARY_TRI`]). Behind a vertex shader, this stage
//! supplies both: the vertex shader's outputs pass through as they are, and
//! each of the three vertices gets its own position as the clip element and
//! all three positions as the corners. The draw stays a triangle list, as
//! the title made it.

use super::bitcode::{Attr, Term, V};
use super::container::SigElement;
use super::shader::{Geometry, Shader};
use crate::ShaderError;
use crate::dxbc::{Container, FourCC};

/// Whether the translated pixel shader `ps` solves its barycentrics: its
/// stage before must hand it [`super::BARY_CLIP`] and [`super::BARY_TRI`]
/// (a mesh program translated [`super::with_mesh_triangles`]).
pub fn wants_triangle(ps: &[u8]) -> bool {
    Container::parse(ps)
        .ok()
        .and_then(|c| c.part(FourCC::ISG1).and_then(|p| super::signature(p.data).ok()))
        .is_some_and(|sig| sig.iter().any(|e| e.name == super::BARY_CLIP))
}

/// Whether the translated mesh program `ms` hands its pixel program the
/// triangle (declares a [`super::BARY_CLIP`] output).
pub fn gives_triangle(ms: &[u8]) -> bool {
    Container::parse(ms)
        .ok()
        .and_then(|c| c.part(FourCC::OSG1).and_then(|p| super::signature(p.data).ok()))
        .is_some_and(|sig| sig.iter().any(|e| e.name == super::BARY_CLIP))
}

/// The geometry stage (a DXIL container) between the translated vertex
/// shader `vs` and pixel shader `ps` when `ps` solves its barycentrics
/// (declares [`super::BARY_CLIP`] inputs); `None` when it does not.
pub fn bary_gs(vs: &[u8], ps: &[u8]) -> Result<Option<Vec<u8>>, ShaderError> {
    let sig = |dxil: &[u8], fourcc| -> Result<Vec<SigElement>, ShaderError> {
        let c = Container::parse(dxil)?;
        match c.part(fourcc) {
            Some(part) => super::signature(part.data),
            None => Ok(Vec::new()),
        }
    };
    let wanted = sig(ps, FourCC::ISG1)?;
    if !wanted.iter().any(|e| e.name == super::BARY_CLIP) {
        return Ok(None);
    }
    build(sig(vs, FourCC::OSG1)?, &wanted).map(Some)
}

/// [`bary_gs`] from the vertex shader's outputs and the pixel shader's inputs.
pub(super) fn build(mut outputs: Vec<SigElement>, ps_inputs: &[SigElement]) -> Result<Vec<u8>, ShaderError> {
    let unsupported = |what| ShaderError::Unsupported { offset: 0, what };
    if outputs.iter().any(|e| e.row.is_none()) {
        return Err(unsupported("barycentrics' stage: a vertex output without a register"));
    }
    let Some(position) = outputs.iter().position(|e| e.kind == 3 && e.comp == 9 && e.cols == 4) else {
        return Err(unsupported("barycentrics' stage: no four-component position"));
    };
    for e in &mut outputs {
        // As `rect.rs`: the modes `emit_program` declares a vertex shader's
        // outputs with.
        e.interp = match (e.kind, e.comp) {
            (3, _) => 4,
            (0 | 6 | 7, 9) => 2,
            (0, _) => 1,
            _ => 0,
        };
        e.usage = (1 << e.cols) - 1;
    }
    let mut s = Shader::new(false);
    s.geometry = Some(Geometry { max_vertices: 3 });
    s.inputs = outputs.clone();
    // The pixel shader's own elements, as it declares them: the clip
    // position per mode, then the corners.
    let mut added: Vec<(usize, Option<u32>)> = Vec::new();
    for e in ps_inputs {
        let corner = if e.name == super::BARY_CLIP {
            None
        } else if e.name == super::BARY_TRI && e.index < 3 {
            Some(e.index)
        } else {
            continue;
        };
        if outputs.iter().any(|o| o.row == e.row) {
            return Err(unsupported("barycentrics' stage: a vertex output in the triangle's rows"));
        }
        outputs.push(SigElement { usage: (1 << e.cols) - 1, ..e.clone() });
        added.push((outputs.len() - 1, corner));
    }
    // The primitive id the pixel shader declares, as `rect.rs` hands it on.
    let primitive = match ps_inputs.iter().find(|e| e.kind == 10 && e.row.is_some()) {
        Some(e) if !outputs.iter().any(|o| o.kind == 10) => {
            if outputs.iter().any(|o| o.row == e.row) {
                return Err(unsupported("barycentrics' stage: a primitive id in a vertex output's register"));
            }
            outputs.push(SigElement { interp: 1, usage: (1 << e.cols) - 1, ..e.clone() });
            Some(outputs.len() - 1)
        }
        _ => None,
    };
    s.outputs = outputs;
    let b = s.entry;
    // Every input of the three vertices: [element][column][vertex].
    let mut corners: Vec<Vec<[V; 3]>> = Vec::new();
    for id in 0..s.inputs.len() {
        let mut columns = Vec::new();
        for col in 0..s.inputs[id].cols {
            columns.push([0, 1, 2].map(|vertex| load(&mut s, id, col, vertex)));
        }
        corners.push(columns);
    }
    // Clip x, y and w of each vertex.
    let clip = |v: usize| [corners[position][0][v], corners[position][1][v], corners[position][3][v]];
    let number = primitive.map(|id| (id, s.op(b, "primitiveID.i32", Attr::ReadNone, s.t.i32, 108, &[])));
    let stream = s.m.i8(0);
    for vertex in 0..3usize {
        for (id, columns) in corners.iter().enumerate() {
            let name = if s.outputs[id].comp == 9 { "storeOutput.f32" } else { "storeOutput.i32" };
            for (col, values) in columns.iter().enumerate() {
                let args = [s.m.i32(id as u32), s.m.i32(0), s.m.i8(col as u8), values[vertex]];
                s.op(b, name, Attr::NoUnwind, s.t.void, 5, &args);
            }
        }
        for &(id, corner) in &added {
            let values = clip(corner.map_or(vertex, |k| k as usize));
            for (col, &value) in values.iter().enumerate().take(usize::from(s.outputs[id].cols)) {
                let args = [s.m.i32(id as u32), s.m.i32(0), s.m.i8(col as u8), value];
                s.op(b, "storeOutput.f32", Attr::NoUnwind, s.t.void, 5, &args);
            }
        }
        if let Some((id, n)) = number {
            let args = [s.m.i32(id as u32), s.m.i32(0), s.m.i8(0), n];
            s.op(b, "storeOutput.i32", Attr::NoUnwind, s.t.void, 5, &args);
        }
        s.op(b, "emitStream", Attr::NoUnwind, s.t.void, 97, &[stream]);
    }
    s.m.terminate(b, Term::Ret);
    Ok(s.finish())
}

/// Column `col` of input `id` at vertex `vertex` of the triangle.
fn load(s: &mut Shader, id: usize, col: u8, vertex: u32) -> V {
    let (name, ty) = if s.inputs[id].comp == 9 {
        ("loadInput.f32", s.t.f32)
    } else {
        ("loadInput.i32", s.t.i32)
    };
    let args = [s.m.i32(id as u32), s.m.i32(0), s.m.i8(col), s.m.i32(vertex)];
    let entry = s.entry;
    s.op(entry, name, Attr::ReadNone, ty, 4, &args)
}
