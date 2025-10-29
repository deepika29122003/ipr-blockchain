import React, { useState } from "react";

function App(){
  const [title, setTitle] = useState("");
  const [desc, setDesc] = useState("");
  const [file, setFile] = useState(null);

  async function uploadToIPFS(file) {
    // Placeholder: replace this with real IPFS upload using ipfs-http-client + Infura/Pinata
    return "QmMockedHashForDemo";
  }

  async function handleRegister(e){
    e.preventDefault();
    let hash = null;
    if (file){
      hash = await uploadToIPFS(file);
    } else {
      alert("Please choose a file for IPFS upload (or modify code to skip).");
      return;
    }
    const res = await fetch("/api/register", {
      method:"POST",
      headers: {"Content-Type":"application/json"},
      body: JSON.stringify({ title, description: desc, ipfsHash: hash })
    });
    const j = await res.json();
    alert("Registered: " + JSON.stringify(j));
  }

  return (
    <div style={{ padding: 20 }}>
      <h2>Register IPR</h2>
      <form onSubmit={handleRegister}>
        <div>
          <label>Title</label><br/>
          <input value={title} onChange={(e)=>setTitle(e.target.value)} required/>
        </div>
        <div>
          <label>Description</label><br/>
          <textarea value={desc} onChange={(e)=>setDesc(e.target.value)} required/>
        </div>
        <div>
          <label>File</label><br/>
          <input type="file" onChange={(e)=>setFile(e.target.files[0])}/>
        </div>
        <button type="submit">Register</button>
      </form>
    </div>
  );
}

export default App;
